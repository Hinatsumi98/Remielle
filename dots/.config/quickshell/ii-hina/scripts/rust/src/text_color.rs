//! Background and text color of a picture on stdin, like scripts/images/text_color.py.
use crate::Result;
use std::io::Read;

fn median(mut v: Vec<u8>) -> u8 {
    v.sort_unstable();
    let n = v.len();
    if n % 2 == 1 { v[n / 2] } else { ((v[n / 2 - 1] as u16 + v[n / 2] as u16) / 2) as u8 }
}

fn hex(c: [u8; 3]) -> String {
    format!("#{:02x}{:02x}{:02x}", c[0], c[1], c[2])
}

pub fn run() -> Result<()> {
    let mut data = vec![];
    std::io::stdin().read_to_end(&mut data)?;
    let picture = image::load_from_memory(&data)?.into_rgb8();
    let (w, h) = picture.dimensions();
    if w == 0 || h == 0 {
        return Err("empty".into());
    }
    let corners = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)].map(|(x, y)| picture.get_pixel(x, y).0);
    let back: [u8; 3] = std::array::from_fn(|c| median(corners.iter().map(|p| p[c]).collect()));
    let squares: Vec<u32> = picture.pixels().map(|p| (0..3).map(|c| (p[c] as i32 - back[c] as i32).pow(2) as u32).sum()).collect();
    // The 5% that differs most from the background is the text
    let mut sorted = squares.clone();
    sorted.sort_unstable();
    let place = (sorted.len() - 1) as f64 * 0.95;
    let (low, t) = (place.floor() as usize, place.fract());
    let (a, b) = ((sorted[low] as f64).sqrt(), (sorted[(low + 1).min(sorted.len() - 1)] as f64).sqrt());
    let limit = if t >= 0.5 { b - (b - a) * (1.0 - t) } else { a + (b - a) * t };
    let text: Vec<[u8; 3]> = picture.pixels().zip(&squares).filter(|(_, &s)| (s as f64).sqrt() >= limit).map(|(p, _)| p.0).collect();
    let color = if text.is_empty() { [255; 3] } else { std::array::from_fn(|c| median(text.iter().map(|p| p[c]).collect())) };
    println!(r#"{{"background": "{}", "text": "{}"}}"#, hex(back), hex(color));
    Ok(())
}
