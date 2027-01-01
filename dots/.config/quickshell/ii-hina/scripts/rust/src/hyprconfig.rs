//! Changes single options in a Hyprland Lua file, like scripts/hyprland/hyprconfigurator.py.
use crate::Result;
use std::{fs, io::Write, os::unix::fs::PermissionsExt, path::Path};

/// What Python's float() takes, because those values are written without quotes
fn is_number(value: &str) -> bool {
    let value = value.trim();
    let bytes = value.as_bytes();
    let digit = |i: Option<usize>| i.and_then(|i| bytes.get(i)).is_some_and(u8::is_ascii_digit);
    for (i, b) in bytes.iter().enumerate() {
        if *b == b'_' && !(digit(i.checked_sub(1)) && digit(Some(i + 1))) {
            return false;
        }
    }
    value.replace('_', "").parse::<f64>().is_ok()
}

fn line_for(key: &str, value: &str) -> String {
    let value = if value == "true" || value == "false" || is_number(value) { value.to_string() } else { format!("\"{value}\"") };
    let parts: Vec<&str> = key.split(':').collect();
    format!("hl.config({{{}={}{}}})\n", parts.join("={"), value, "}".repeat(parts.len() - 1))
}

/// Is this the line that sets the key?
fn sets(line: &str, key: &str) -> bool {
    let Some(mut rest) = line.trim_start().strip_prefix("hl.config({") else { return false };
    for (i, part) in key.split(':').enumerate() {
        if i > 0 {
            let Some(inside) = rest.strip_prefix('{') else { return false };
            rest = inside;
        }
        let Some(after) = rest.trim_start().strip_prefix(part).and_then(|rest| rest.trim_start().strip_prefix('=')) else { return false };
        rest = after;
    }
    true
}

fn change(text: &str, set: &[(String, String)], reset: &[String]) -> String {
    let text = text.replace("\r\n", "\n").replace('\r', "\n");
    let mut found = vec![false; set.len()];
    let mut out = String::with_capacity(text.len() + 64);
    for line in text.split_inclusive('\n') {
        if reset.iter().any(|key| sets(line, key)) {
            continue;
        }
        if let Some(i) = set.iter().position(|(key, _)| sets(line, key)) {
            out += &line_for(&set[i].0, &set[i].1);
            found[i] = true;
        } else {
            out += line;
        }
    }
    for ((key, value), _) in set.iter().zip(found).filter(|(_, found)| !found) {
        if !out.is_empty() && !out.ends_with('\n') {
            out.push('\n');
        }
        out += &line_for(key, value);
    }
    out
}

pub fn run(args: &[String]) -> Result<()> {
    let (mut file, mut set, mut reset) = (None, Vec::<(String, String)>::new(), vec![]);
    let mut args = args.iter();
    while let Some(arg) = args.next() {
        let mut value = || args.next().cloned().ok_or("missing value");
        match arg.as_str() {
            "--file" => file = Some(value()?),
            "--reset" => reset.push(value()?),
            "--set" => {
                let (key, new) = (value()?, value()?);
                if new == "[[EMPTY]]" {
                    reset.push(key);
                } else if let Some(old) = set.iter_mut().find(|(other, _)| *other == key) {
                    old.1 = new;
                } else {
                    set.push((key, new));
                }
            }
            other => return Err(format!("unknown option {other}").into()),
        }
    }
    let file = file.ok_or("missing --file")?;
    if file.starts_with('~') || set.is_empty() && reset.is_empty() {
        return Err("nothing to do here".into());
    }
    let path = std::path::absolute(Path::new(&file))?;
    let (old, mode) = if path.exists() { (fs::read_to_string(&path)?, fs::metadata(&path)?.permissions().mode()) } else { (String::new(), 0o644) };
    let folder = path.parent().ok_or("not a file")?;
    fs::create_dir_all(folder)?;
    // Written next to it and then swapped, so Hyprland never reads half a file
    let temporary = folder.join(format!(".{}.{}", path.file_name().ok_or("not a file")?.to_string_lossy(), std::process::id()));
    let written = (|| -> Result<()> {
        let mut out = fs::OpenOptions::new().write(true).create_new(true).open(&temporary)?;
        out.write_all(change(&old, &set, &reset).as_bytes())?;
        fs::set_permissions(&temporary, fs::Permissions::from_mode(mode))?;
        Ok(fs::rename(&temporary, &path)?)
    })();
    if written.is_err() {
        let _ = fs::remove_file(&temporary);
    }
    written
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn writes_values() {
        assert_eq!(line_for("general:gaps_in", "5"), "hl.config({general={gaps_in=5}})\n");
        assert_eq!(line_for("a:b:c", "us,de"), "hl.config({a={b={c=\"us,de\"}}})\n");
        assert_eq!(line_for("x", "true"), "hl.config({x=true})\n");
    }

    #[test]
    fn only_touches_its_line() {
        let old = "-- mine\nhl.config({general={gaps_in=5}})\nhl.config({ general ={ gaps_out=1}})\nlast";
        let new = change(old, &[("general:gaps_out".into(), "9".into()), ("misc:vrr".into(), "1".into())], &["general:gaps_in".into()]);
        assert_eq!(new, "-- mine\nhl.config({general={gaps_out=9}})\nlast\nhl.config({misc={vrr=1}})\n");
        assert!(!sets("hl.config({general={gaps_in_x=5}})", "general:gaps_in"));
    }
}
