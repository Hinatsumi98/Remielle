//! Finds the calmest (or busiest) spot of a wallpaper for a widget, like scripts/images/least_busy_region.py.
use crate::{pictures, Result};

/// Lanczos weights as OpenCV rounds them
fn weights(x: f32) -> [i32; 8] {
    const S45: f64 = std::f64::consts::FRAC_1_SQRT_2;
    const CS: [[f64; 2]; 8] = [[1.0, 0.0], [-S45, -S45], [0.0, 1.0], [S45, -S45], [-1.0, 0.0], [S45, S45], [0.0, -1.0], [-S45, S45]];
    let y0 = -(x + 3.0) as f64 * std::f64::consts::PI * 0.25;
    let (s0, c0) = y0.sin_cos();
    let mut c = [0f32; 8];
    let mut sum = 0f32;
    for i in 0..8 {
        let y = -(x + 3.0 - i as f32);
        if y.abs() >= 1e-6 {
            let y = y as f64 * std::f64::consts::PI * 0.25;
            c[i] = ((CS[i][0] * s0 + CS[i][1] * c0) / (y * y)) as f32;
        } else {
            c[i] = 1e30;
        }
        sum += c[i];
    }
    c.map(|v| (v * (1.0 / sum) * 2048.0).round_ties_even() as i32)
}

/// For each new pixel: the first of eight old ones, and their weights
fn table(size: usize, new: usize) -> Vec<(i32, [i32; 8])> {
    let scale = size as f64 / new as f64;
    (0..new)
        .map(|d| {
            let f = ((d as f64 + 0.5) * scale - 0.5) as f32;
            let s = f.floor();
            (s as i32 - 3, weights(f - s))
        })
        .collect()
}

pub fn run(args: &[String]) -> Result<()> {
    let (mut path, mut busiest) = (None, false);
    let (mut w, mut h, mut sw, mut sh, mut stride, mut pad_x, mut pad_y) = (300usize, 200usize, 1920usize, 1080usize, 10usize, 50usize, 50usize);
    let mut args = args.iter();
    while let Some(arg) = args.next() {
        let mut value = || -> Result<usize> { Ok(args.next().ok_or("missing value")?.parse()?) };
        match arg.as_str() {
            "--width" => w = value()?,
            "--height" => h = value()?,
            "--screen-width" => sw = value()?,
            "--screen-height" => sh = value()?,
            "--stride" => stride = value()?.max(1),
            "--horizontal-padding" => pad_x = value()?,
            "--vertical-padding" => pad_y = value()?,
            "--busiest" => busiest = true,
            other if !other.starts_with('-') && path.is_none() => path = Some(other.to_string()),
            other => return Err(format!("unknown option {other}").into()),
        }
    }
    let asked = (w, h);
    let picture = pictures::open(&path.ok_or("missing picture")?)?.into_rgb8();
    let (ow, oh) = (picture.width() as usize, picture.height() as usize);
    if sw == 0 || sh == 0 || ow == 0 || oh == 0 {
        return Err("empty".into());
    }

    // Fill the screen and keep the middle; only that part is worked out
    let scale = (sw as f64 / ow as f64).max(sh as f64 / oh as f64);
    let (nw, nh) = ((ow as f64 * scale) as usize, (oh as f64 * scale) as usize);
    let (cw, ch) = (nw.min(sw), nh.min(sh));
    let (left, top) = ((nw - cw) / 2, (nh - ch) / 2);
    let (xs, ys) = (table(ow, nw), table(oh, nh));
    // The same rounding as libpng, which makes the grays for OpenCV. The weights add up to 1 << 15.
    let gray: Vec<u8> = picture.pixels().map(|p| ((p[0] as u32 * 9797 + p[1] as u32 * 19234 + p[2] as u32 * 3737) >> 15) as u8).collect();
    let mut rows: Vec<Option<Vec<i32>>> = vec![None; oh];
    let clamp = |i: i32, n: usize| i.clamp(0, n as i32 - 1) as usize;
    let mut done = 0;
    // Sums of everything above and to the left, which give the variance of any rectangle
    let (mut sums, mut squares) = (vec![0u64; (cw + 1) * (ch + 1)], vec![0u64; (cw + 1) * (ch + 1)]);
    for y in 0..ch {
        let (first, wy) = &ys[y + top];
        let wanted: [usize; 8] = std::array::from_fn(|i| clamp(first + i as i32, oh));
        while done < wanted[0] {
            rows[done] = None;
            done += 1;
        }
        for &row in &wanted {
            if rows[row].is_none() {
                let line = &gray[row * ow..][..ow];
                let mix = |(first, wx): &(i32, [i32; 8])| {
                    if *first >= 0 && *first as usize + 8 <= ow {
                        line[*first as usize..][..8].iter().zip(wx).map(|(&p, w)| p as i32 * w).sum()
                    } else {
                        (0..8).map(|i| line[clamp(first + i as i32, ow)] as i32 * wx[i]).sum()
                    }
                };
                rows[row] = Some(xs[left..left + cw].iter().map(mix).collect::<Vec<i32>>());
            }
        }
        let lines = wanted.map(|row| rows[row].as_deref().unwrap());
        let (mut sum, mut square) = (0u64, 0u64);
        for x in 0..cw {
            let total: i32 = (0..8).map(|i| lines[i][x].wrapping_mul(wy[i])).fold(0, i32::wrapping_add);
            let value = (total.wrapping_add(1 << 21) >> 22).clamp(0, 255) as u64;
            sum += value;
            square += value * value;
            let at = (y + 1) * (cw + 1) + x + 1;
            sums[at] = sums[at - cw - 1] + sum;
            squares[at] = squares[at - cw - 1] + square;
        }
    }

    if pad_x * 2 >= cw || pad_y * 2 >= ch {
        pad_x = pad_x.min((cw - 1) / 2);
        pad_y = pad_y.min((ch - 1) / 2);
    }
    w = w.min(cw - 2 * pad_x);
    h = h.min(ch - 2 * pad_y);
    let area = (w * h) as f64;
    let part = |t: &[u64], x: usize, y: usize| {
        let (a, b) = (y * (cw + 1) + x, (y + h) * (cw + 1) + x);
        (t[b + w] + t[a] - t[b] - t[a + w]) as f64
    };
    let mut best: Option<(f64, usize, usize)> = None;
    for y in (pad_y..=(ch + 1).saturating_sub(h + pad_y).max(pad_y)).step_by(stride) {
        for x in (pad_x..=(cw + 1).saturating_sub(w + pad_x).max(pad_x)).step_by(stride) {
            if x + w > cw || y + h > ch {
                continue;
            }
            let mean = part(&sums, x, y) / area;
            let variance = part(&squares, x, y) / area - mean * mean;
            if best.is_none_or(|(old, ..)| if busiest { variance > old } else { variance < old }) {
                best = Some((variance, x, y));
            }
        }
    }
    let (variance, x, y) = best.ok_or("no spot fits")?;
    println!(
        r#"{{"center_x": {}, "center_y": {}, "width": {}, "height": {}, "variance": {variance:?}}}"#,
        x + asked.0 / 2, y + asked.1 / 2, asked.0, asked.1
    );
    Ok(())
}
