//! Faster versions of some of ii-hina's scripts. Everything here has a script next to it that does the
//! same and takes over when this exits with an error, so an unknown option or file type just stops.
mod hyprconfig;
mod pictures;
mod quiet;
mod regions;
mod sort;
mod stats;
mod text_color;
mod thumbs;

pub type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let rest = args.get(1..).unwrap_or(&[]);
    let result = match args.first().map(String::as_str) {
        Some("regions") => regions::run(rest),
        Some("quiet-spot") => quiet::run(rest),
        Some("text-color") => text_color::run(),
        Some("hyprconfig") => hyprconfig::run(rest),
        Some("stats") => stats::run(rest),
        Some("thumbs") => thumbs::run(rest),
        _ => Err("usage: ii-hina-tools regions|quiet-spot|text-color|hyprconfig|stats|thumbs ...".into()),
    };
    if let Err(error) = result {
        eprintln!("ii-hina-tools: {error}");
        std::process::exit(3);
    }
}
