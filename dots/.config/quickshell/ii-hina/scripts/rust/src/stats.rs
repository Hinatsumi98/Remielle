//! Disk, temperature and graphics card numbers, like scripts/widgets/stats.sh.
use crate::Result;
use std::{ffi::CString, fs, path::PathBuf};

fn read(path: PathBuf) -> Option<String> {
    Some(fs::read_to_string(path).ok()?.trim().to_string())
}

fn folders(parent: &str, prefix: &str) -> Vec<PathBuf> {
    let mut list: Vec<PathBuf> = fs::read_dir(parent)
        .into_iter()
        .flatten()
        .flatten()
        .map(|entry| entry.path())
        .filter(|path| path.file_name().is_some_and(|name| name.to_string_lossy().starts_with(prefix)))
        .collect();
    list.sort();
    list
}

fn degrees(text: String) -> Option<i64> {
    Some(text.parse::<i64>().ok()? / 1000)
}

pub fn run(wanted: &[String]) -> Result<()> {
    let mut out = String::new();
    for metric in wanted {
        match metric.as_str() {
            "disk" => {
                let home = CString::new(std::env::var("HOME")?)?;
                let mut info: libc::statvfs = unsafe { std::mem::zeroed() };
                if unsafe { libc::statvfs(home.as_ptr(), &mut info) } != 0 {
                    return Err("no disk".into());
                }
                let block = info.f_frsize as u64;
                out += &format!("disk {} {}\n", info.f_blocks as u64 * block, (info.f_blocks - info.f_bfree) as u64 * block);
            }
            "temperature" => {
                let sensor = folders("/sys/class/hwmon", "hwmon").into_iter().find_map(|dir| {
                    let name = read(dir.join("name"))?;
                    ["coretemp", "k10temp", "zenpower", "cpu_thermal"].contains(&name.as_str()).then(|| read(dir.join("temp1_input")).and_then(degrees))?
                });
                if let Some(heat) = sensor {
                    out += &format!("temperature {heat}\n");
                }
            }
            "gpu" => {
                let card = folders("/sys/class/drm", "card").into_iter().find_map(|card| Some((read(card.join("device/gpu_busy_percent"))?, card)));
                let Some((busy, card)) = card else { return Err("needs nvidia-smi".into()) };
                let heat = folders(&card.join("device/hwmon").to_string_lossy(), "hwmon").into_iter().find_map(|dir| read(dir.join("temp1_input")).and_then(degrees));
                out += &format!("gpu {busy} {}\n", heat.unwrap_or(0));
            }
            _ => {}
        }
    }
    print!("{out}");
    Ok(())
}
