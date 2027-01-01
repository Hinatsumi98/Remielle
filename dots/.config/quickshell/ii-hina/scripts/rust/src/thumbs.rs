//! Small versions of pictures in ~/.cache/thumbnails, a few at a time.
use crate::{pictures, Result};
use fast_image_resize::{images::Image, IntoImageView, Resizer};
use std::{
    fs,
    path::{Path, PathBuf},
    process::{Command, Stdio},
    sync::atomic::{AtomicUsize, Ordering},
};

const NATIVE: [&str; 5] = ["jpg", "jpeg", "png", "webp", "bmp"];
const OTHERS: [&str; 2] = ["avif", "svg"]; // ImageMagick reads these

/// The same as file:// with encodeURIComponent() for every part, which is what ThumbnailImage.qml looks for
fn address(path: &Path) -> String {
    use std::os::unix::ffi::OsStrExt;
    let mut out = String::from("file://");
    for &b in path.as_os_str().as_bytes() {
        if b.is_ascii_alphanumeric() || b"/-_.!~*'()".contains(&b) {
            out.push(b as char);
        } else {
            out += &format!("%{b:02X}");
        }
    }
    out
}

fn extension(path: &Path) -> String {
    path.extension().unwrap_or_default().to_string_lossy().to_lowercase()
}

fn make(path: &Path, cache: &Path, size: u32) -> Result<()> {
    let out = cache.join(format!("{:x}.png", md5::compute(address(path))));
    let changed = |path: &Path| fs::metadata(path).and_then(|info| info.modified());
    if let (Ok(made), Ok(source)) = (changed(&out), changed(path)) {
        if made >= source {
            return Ok(());
        }
    }
    // Written under another name first, so nobody loads half a picture
    let temporary = out.with_extension(format!("{}.part.png", std::process::id()));
    let native = || -> Result<()> {
        let picture = pictures::open(path.to_str().ok_or("name")?)?;
        let picture = if picture.color().has_alpha() { picture.into_rgba8().into() } else { image::DynamicImage::from(picture.into_rgb8()) };
        let (w, h) = (picture.width(), picture.height());
        let scale = size as f64 / w.max(h) as f64;
        let side = |n: u32| ((n as f64 * scale).round() as u32).max(1);
        let mut small = Image::new(side(w), side(h), picture.pixel_type().ok_or("colors")?);
        Resizer::new().resize(&picture, &mut small, None)?;
        image::save_buffer_with_format(&temporary, small.buffer(), small.width(), small.height(), picture.color(), image::ImageFormat::Png)?;
        Ok(())
    };
    let made = NATIVE.contains(&extension(path).as_str()) && native().is_ok()
        || Command::new("magick").arg(path).args(["-resize", &format!("{size}x{size}")]).arg(&temporary).stderr(Stdio::null()).status()?.success();
    if made {
        fs::rename(&temporary, &out)?;
        Ok(())
    } else {
        let _ = fs::remove_file(&temporary);
        Err("couldn't be read".into())
    }
}

pub fn run(args: &[String]) -> Result<()> {
    let (mut name, mut folder, mut file) = ("normal".to_string(), None, None);
    let mut args = args.iter();
    while let Some(arg) = args.next() {
        let value = args.next().ok_or("missing value")?;
        match arg.as_str() {
            "-s" | "--size" => name = value.clone(),
            "-d" | "--directory" => folder = Some(PathBuf::from(value)),
            "-f" | "--file" => file = Some(PathBuf::from(value)),
            other => return Err(format!("unknown option {other}").into()),
        }
    }
    let size = match name.as_str() {
        "normal" => 128,
        "large" => 256,
        "x-large" => 512,
        "xx-large" => 1024,
        _ => return Err("unknown size".into()),
    };
    let base = std::env::var_os("XDG_CACHE_HOME").filter(|dir| !dir.is_empty()).map(PathBuf::from);
    let cache = base.map_or_else(|| std::env::var("HOME").map(|home| Path::new(&home).join(".cache")), Ok)?.join("thumbnails").join(&name);
    fs::create_dir_all(&cache)?;

    if let Some(file) = file {
        return make(&std::path::absolute(file)?, &cache, size);
    }
    let folder = std::path::absolute(folder.ok_or("missing folder")?)?;
    let mut files: Vec<(std::time::SystemTime, PathBuf)> = fs::read_dir(&folder)?
        .flatten()
        .map(|entry| entry.path())
        .filter(|path| path.is_file() && (NATIVE.contains(&extension(path).as_str()) || OTHERS.contains(&extension(path).as_str())))
        .map(|path| (fs::metadata(&path).and_then(|info| info.modified()).unwrap_or(std::time::UNIX_EPOCH), path))
        .collect();
    files.sort_by(|a, b| b.cmp(a)); // The newest are at the top of the wallpaper selector
    let (next, done) = (AtomicUsize::new(0), AtomicUsize::new(0));
    let workers = std::thread::available_parallelism().map_or(2, |n| n.get()).div_ceil(2).min(6);
    std::thread::scope(|scope| {
        for _ in 0..workers {
            scope.spawn(|| {
                while let Some((_, path)) = files.get(next.fetch_add(1, Ordering::Relaxed)) {
                    let _ = make(path, &cache, size); // One broken picture shouldn't stop the rest
                    println!("PROGRESS {}/{} FILE {}", done.fetch_add(1, Ordering::Relaxed) + 1, files.len(), path.display());
                }
            });
        }
    });
    Ok(())
}

#[cfg(test)]
mod tests {
    #[test]
    fn encodes_names() {
        assert_eq!(super::address(std::path::Path::new("/a b/é(1)'!.png")), "file:///a%20b/%C3%A9(1)'!.png");
    }
}
