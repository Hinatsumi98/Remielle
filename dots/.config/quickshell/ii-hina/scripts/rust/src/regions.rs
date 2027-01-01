//! Finds windows, pictures and other areas in a screenshot, like scripts/images/find_regions.py.
//!
//! Selective search and graph segmentation follow OpenCV's ximgproc module, by Maximilien Cuony
//! (LTS2, EPFL), Copyright (C) 2013 OpenCV Foundation, 3-clause BSD license. The full notice is in
//! LICENSE-opencv next to Cargo.toml.
use crate::{pictures, sort::sort, Result};
use std::collections::HashSet;

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
struct Rect {
    x: i32,
    y: i32,
    w: i32,
    h: i32,
}

impl Rect {
    fn area(self) -> i32 {
        self.w * self.h
    }
    fn union(self, o: Rect) -> Rect {
        let (x, y) = (self.x.min(o.x), self.y.min(o.y));
        Rect { x, y, w: (self.x + self.w).max(o.x + o.w) - x, h: (self.y + self.h).max(o.y + o.h) - y }
    }
}

/// One channel
#[derive(Clone)]
struct Plane<T> {
    w: usize,
    h: usize,
    v: Vec<T>,
}

/// Mirrors without repeating the edge, like BORDER_REFLECT_101
fn mirror(mut i: i32, n: i32) -> usize {
    if n == 1 {
        return 0;
    }
    while i < 0 || i >= n {
        i = if i < 0 { -i } else { 2 * n - 2 - i };
    }
    i as usize
}

// ---- Smaller and other colors ----

fn shrink(rgb: &[u8], w: usize, h: usize, nw: usize, nh: usize) -> Vec<[u8; 3]> {
    let (sx, sy) = (w as f64 / nw as f64, h as f64 / nh as f64);
    let (ix, iy) = (sx.round() as usize, sy.round() as usize);
    if (sx - ix as f64).abs() < f64::EPSILON && (sy - iy as f64).abs() < f64::EPSILON {
        let scale = 1f32 / (ix * iy) as f32;
        let mut out = Vec::with_capacity(nw * nh);
        for y in 0..nh {
            for x in 0..nw {
                let mut sum = [0u32; 3];
                for row in y * iy..(y + 1) * iy {
                    for p in rgb[(row * w + x * ix) * 3..][..ix * 3].chunks_exact(3) {
                        for c in 0..3 {
                            sum[c] += p[c] as u32;
                        }
                    }
                }
                out.push(sum.map(|s| (s as f32 * scale).round_ties_even() as u8));
            }
        }
        return out;
    }
    let parts = |n: usize, size: usize, scale: f64| -> Vec<Vec<(usize, f32)>> {
        (0..n)
            .map(|d| {
                let (from, to) = (d as f64 * scale, d as f64 * scale + scale);
                let cell = scale.min(size as f64 - from);
                let last = (to.floor() as usize).min(size - 1);
                let first = (from.ceil() as usize).min(last);
                let mut list = vec![];
                if first as f64 - from > 1e-3 {
                    list.push((first - 1, ((first as f64 - from) / cell) as f32));
                }
                list.extend((first..last).map(|s| (s, (1.0 / cell) as f32)));
                if to - last as f64 > 1e-3 {
                    list.push((last, ((to - last as f64).min(1.0).min(cell) / cell) as f32));
                }
                list
            })
            .collect()
    };
    let (xs, ys) = (parts(nw, w, sx), parts(nh, h, sy));
    let mut out = Vec::with_capacity(nw * nh);
    for rows in &ys {
        let mut line = vec![[0f32; 3]; nw];
        for &(row, beta) in rows {
            for (x, columns) in xs.iter().enumerate() {
                let mut sum = [0f32; 3];
                for &(column, alpha) in columns {
                    for c in 0..3 {
                        sum[c] += rgb[(row * w + column) * 3 + c] as f32 * alpha;
                    }
                }
                for c in 0..3 {
                    line[x][c] += sum[c] * beta;
                }
            }
        }
        out.extend(line.iter().map(|p| p.map(|s| s.round_ties_even().clamp(0.0, 255.0) as u8)));
    }
    out
}

fn to_hsv(pixels: &[[u8; 3]]) -> Vec<[u8; 3]> {
    let table = |top: f64, step: f64| -> Vec<i32> {
        (0..256).map(|i| if i == 0 { 0 } else { (top / (step * i as f64)).round_ties_even() as i32 }).collect()
    };
    let (sdiv, hdiv) = (table((255 << 12) as f64, 1.0), table((180 << 12) as f64, 6.0));
    pixels
        .iter()
        .map(|p| {
            let [r, g, b] = p.map(|c| c as i32);
            let v = r.max(g).max(b);
            let diff = v - r.min(g).min(b);
            let s = (diff * sdiv[v as usize] + (1 << 11)) >> 12;
            let h = if v == r { g - b } else if v == g { b - r + 2 * diff } else { r - g + 4 * diff };
            let h = (h * hdiv[diff as usize] + (1 << 11)) >> 12;
            [if h < 0 { h + 180 } else { h } as u8, s as u8, v as u8]
        })
        .collect()
}

fn to_lab(pixels: &[[u8; 3]]) -> Vec<[u8; 3]> {
    let gamma: Vec<i32> = (0..256)
        .map(|i| {
            let x = i as f64 / 255.0;
            let y = if x <= 0.04045 { x / 12.92 } else { ((x + 0.055) / 1.055).powf(2.4) };
            (2040.0 * y).round_ties_even() as i32
        })
        .collect();
    let root: Vec<i32> = (0..3072)
        .map(|i| {
            let x = i as f64 / 2040.0;
            let y = if x < 216.0 / 24389.0 { x * (841.0 / 108.0) + 16.0 / 116.0 } else { x.cbrt() };
            (32768.0 * y).round_ties_even() as i32
        })
        .collect();
    let white = [0.950456, 1.0, 1.088754];
    let matrix = [[0.412453, 0.357580, 0.180423], [0.212671, 0.715160, 0.072169], [0.019334, 0.119193, 0.950227]];
    let m: Vec<[i32; 3]> = (0..3).map(|i| matrix[i].map(|c: f64| (4096.0 * c / white[i]).round_ties_even() as i32)).collect();
    pixels
        .iter()
        .map(|p| {
            let linear = p.map(|c| gamma[c as usize]);
            let f = |i: usize| root[((m[i][0] * linear[0] + m[i][1] * linear[1] + m[i][2] * linear[2] + 2048) >> 12) as usize];
            let (x, y, z) = (f(0), f(1), f(2));
            let l = (296 * y - 1336934 + (1 << 14)) >> 15;
            let a = (500 * (x - y) + (128 << 15) + (1 << 14)) >> 15;
            let b = (200 * (y - z) + (128 << 15) + (1 << 14)) >> 15;
            [l, a, b].map(|c| c.clamp(0, 255) as u8)
        })
        .collect()
}

// ---- Graph segmentation ----

fn blur(pixels: &[[u8; 3]], w: usize, h: usize, sigma: f64) -> Vec<[f32; 3]> {
    let size = ((sigma * 8.0 + 1.0).round_ties_even() as i32) | 1;
    let half = size / 2;
    let raw: Vec<f64> = (-half..=half).map(|x| (-0.5 / (sigma * sigma) * (x * x) as f64).exp()).collect();
    let total: f64 = raw.iter().sum();
    let kernel: Vec<f32> = raw.iter().map(|x| (x / total) as f32).collect();
    let mut rows = vec![[0f32; 3]; w * h];
    for y in 0..h {
        for x in 0..w {
            for c in 0..3 {
                rows[y * w + x][c] =
                    (-half..=half).map(|k| pixels[y * w + mirror(x as i32 + k, w as i32)][c] as f32 * kernel[(k + half) as usize]).sum();
            }
        }
    }
    let mut out = vec![[0f32; 3]; w * h];
    for y in 0..h {
        for x in 0..w {
            for c in 0..3 {
                let at = |k: i32| rows[mirror(y as i32 + k, h as i32) * w + x][c];
                out[y * w + x][c] = (1..=half).fold(at(0) * kernel[half as usize], |sum, k| sum + (at(k) + at(-k)) * kernel[(half + k) as usize]);
            }
        }
    }
    out
}

struct Sets(Vec<(u32, i32)>);

impl Sets {
    fn base(&mut self, p: u32) -> u32 {
        let mut base = p;
        while base != self.0[base as usize].0 {
            base = self.0[base as usize].0;
        }
        self.0[p as usize].0 = base;
        base
    }
    fn size(&self, p: u32) -> i32 {
        self.0[p as usize].1
    }
    fn join(&mut self, mut a: u32, mut b: u32) {
        if self.size(a) < self.size(b) {
            std::mem::swap(&mut a, &mut b);
        }
        self.0[b as usize].0 = a;
        self.0[a as usize].1 += self.size(b);
    }
}

#[derive(Clone, Copy)]
struct Edge {
    weight: f32,
    from: u32,
    to: u32,
}

/// Edges between neighbouring pixels, the closest colors first
fn edges(image: &[[f32; 3]], w: usize, h: usize) -> Vec<Edge> {
    let mut list = Vec::with_capacity(w * h * 4);
    for y in 0..h as i32 {
        for x in 0..w as i32 {
            for (dy, dx) in [(-1, 0), (0, -1), (1, 0), (0, 1)] {
                let (y2, x2) = (y + dy, x + dx);
                if y2 < 0 || x2 < 0 || y2 >= h as i32 || x2 >= w as i32 {
                    continue;
                }
                let (from, to) = ((y as usize * w + x as usize) as u32, (y2 as usize * w + x2 as usize) as u32);
                let (a, b) = (image[from as usize], image[to as usize]);
                let sum = (0..3).fold(0f32, |sum, c| sum + (a[c] - b[c]) * (a[c] - b[c]));
                list.push(Edge { weight: sum.sqrt(), from, to });
            }
        }
    }
    sort(&mut list, &|a, b| a.weight < b.weight);
    list
}

/// The number of the segment each pixel is in
fn segments(mut edges: Vec<Edge>, count: usize, k: f32) -> (Vec<u32>, usize) {
    const SMALLEST: i32 = 100;
    let mut sets = Sets((0..count as u32).map(|i| (i, 1)).collect());
    let mut thresholds = vec![k; count];
    for edge in &mut edges {
        let (a, b) = (sets.base(edge.from), sets.base(edge.to));
        if a != b && edge.weight <= thresholds[a as usize] && edge.weight <= thresholds[b as usize] {
            sets.join(a, b);
            let a = sets.base(a);
            thresholds[a as usize] = edge.weight + k / sets.size(a) as f32;
            edge.weight = 0.0;
        }
    }
    for edge in edges.iter().filter(|edge| edge.weight > 0.0) {
        let (a, b) = (sets.base(edge.from), sets.base(edge.to));
        if a != b && (sets.size(a) < SMALLEST || sets.size(b) < SMALLEST) {
            sets.join(a, b);
        }
    }
    let mut names = vec![u32::MAX; count];
    let mut next = 0;
    let map = (0..count as u32)
        .map(|p| {
            let base = sets.base(p) as usize;
            if names[base] == u32::MAX {
                names[base] = next;
                next += 1;
            }
            names[base]
        })
        .collect();
    (map, next as usize)
}

// ---- What segments look like ----

fn scharr(p: &Plane<u8>) -> (Plane<f32>, Plane<f32>) {
    let (w, h) = (p.w as i32, p.h as i32);
    let at = |x: i32, y: i32| p.v[mirror(y, h) * p.w + mirror(x, w)] as i32;
    let (mut dx, mut dy) = (Vec::with_capacity(p.v.len()), Vec::with_capacity(p.v.len()));
    for y in 0..h {
        for x in 0..w {
            let (tl, tr, bl, br) = (at(x - 1, y - 1), at(x + 1, y - 1), at(x - 1, y + 1), at(x + 1, y + 1));
            dx.push((3 * (tr - tl) + 10 * (at(x + 1, y) - at(x - 1, y)) + 3 * (br - bl)) as f32);
            dy.push((3 * (bl - tl) + 10 * (at(x, y + 1) - at(x, y - 1)) + 3 * (br - tr)) as f32);
        }
    }
    (Plane { w: p.w, h: p.h, v: dx }, Plane { w: p.w, h: p.h, v: dy })
}

fn turned_size(cx: f32, cy: f32, w: usize, h: usize, degrees: f64) -> (usize, usize) {
    let angle = degrees * std::f64::consts::PI / 180.0;
    let (b, a) = (angle.cos() as f32 * 0.5, angle.sin() as f32 * 0.5);
    let (w, h) = (w as f32, h as f32);
    let (x0, y0) = (cx - a * h - b * w, cy + b * h - a * w);
    let (x1, y1) = (cx + a * h - b * w, cy - b * h - a * w);
    let side = |c: f32, p: f32, q: f32| {
        let all = [p, q, 2.0 * c - p, 2.0 * c - q];
        (all.iter().copied().fold(f32::MIN, f32::max).ceil() - all.iter().copied().fold(f32::MAX, f32::min).floor()) as usize + 1
    };
    (side(cx, x0, x1), side(cy, y0, y1))
}

/// Turns around a point, with the result moved by (mx, my). `mix` blends the four closest pixels.
fn turn<T: Copy + Default>(p: &Plane<T>, center: (f64, f64), degrees: f64, moved: (f64, f64), w: usize, h: usize, mix: impl Fn([T; 4], f32, f32) -> T) -> Plane<T> {
    let angle = degrees * std::f64::consts::PI / 180.0;
    let (a, b) = (angle.cos(), angle.sin());
    let m = [a, b, (1.0 - a) * center.0 - b * center.1 + moved.0, -b, a, b * center.0 + (1.0 - a) * center.1 + moved.1];
    let d = 1.0 / (m[0] * m[4] - m[1] * m[3]);
    let (a11, a22, a12, a21) = (m[4] * d, m[0] * d, -m[1] * d, -m[3] * d);
    let (b1, b2) = (-a11 * m[2] - a12 * m[5], -a21 * m[2] - a22 * m[5]);
    let fixed = |x: f64| (x * 1024.0).round_ties_even() as i32;
    let at = |x: i32, y: i32| if x < 0 || y < 0 || x >= p.w as i32 || y >= p.h as i32 { T::default() } else { p.v[y as usize * p.w + x as usize] };
    let mut v = Vec::with_capacity(w * h);
    for y in 0..h {
        let (x0, y0) = (fixed(a12 * y as f64 + b1) + 16, fixed(a22 * y as f64 + b2) + 16);
        for x in 0..w {
            let (sx, sy) = ((x0 + fixed(a11 * x as f64)) >> 5, (y0 + fixed(a21 * x as f64)) >> 5);
            let (px, py) = (sx >> 5, sy >> 5);
            v.push(mix([at(px, py), at(px + 1, py), at(px, py + 1), at(px + 1, py + 1)], (sx & 31) as f32 / 32.0, (sy & 31) as f32 / 32.0));
        }
    }
    Plane { w, h, v }
}

fn blend(p: [f32; 4], x: f32, y: f32) -> f32 {
    p[0] * ((1.0 - x) * (1.0 - y)) + p[1] * (x * (1.0 - y)) + p[2] * ((1.0 - x) * y) + p[3] * (x * y)
}

/// Edges in eight directions, each as 0 to 9 per pixel
fn directions(plane: &Plane<u8>) -> Vec<Vec<u8>> {
    let (w, h) = (plane.w, plane.h);
    let (dx, dy) = scharr(plane);
    let (cx, cy) = (w as f32 / 2.0, h as f32 / 2.0);
    let (bw, bh) = turned_size(cx, cy, w, h, 45.0);
    let moved = (bw as f64 / 2.0 - cx as f64, bh as f64 / 2.0 - cy as f64);
    let tilted = turn(plane, (cx as f64, cy as f64), 45.0, moved, bw, bh, |p: [u8; 4], x, y| (blend(p.map(f32::from), x, y) + 0.5).floor() as u8);
    let (tx, ty) = scharr(&tilted);
    let (left, top) = (bw.saturating_sub(w) / 2, bh.saturating_sub(h) / 2);
    let back = |p: &Plane<f32>| {
        let center = (bw / 2, bh / 2);
        let (fw, fh) = turned_size(center.0 as f32, center.1 as f32, bw, bh, -45.0);
        let full = turn(p, (center.0 as f64, center.1 as f64), -45.0, (0.0, 0.0), fw, fh, blend);
        let v = (0..h).flat_map(|y| full.v[(y + top) * fw + left..][..w].to_vec()).collect();
        Plane { w, h, v }
    };
    let mut out = vec![];
    for p in [dx, dy, back(&tx), back(&ty)] {
        for positive in [true, false] {
            let part: Vec<f32> = p.v.iter().map(|&x| if (x > 0.0) == positive { x } else { 0.0 }).collect();
            let low = part.iter().copied().fold(f32::MAX, f32::min) as f64;
            let high = part.iter().copied().fold(f32::MIN, f32::max) as f64;
            let (scale, shift) = ((255.0 / (high - low)) as f32, (-255.0 * low / (high - low)) as f32);
            out.push(
                part.iter()
                    .map(|&x| {
                        let value = (x * scale + shift).round_ties_even(); // Not a number if it's all the same, which becomes 0
                        ((value.clamp(0.0, 255.0) as u8) as f32 / 25.6) as u8
                    })
                    .collect(),
            );
        }
    }
    out
}

/// How much of a segment has each color and texture
#[derive(Clone)]
struct Histograms {
    size: usize,
    v: Vec<f32>,
}

impl Histograms {
    fn similarity(&self, a: usize, b: usize) -> f32 {
        let (a, b) = (&self.v[a * self.size..][..self.size], &self.v[b * self.size..][..self.size]);
        a.iter().zip(b).fold(0f32, |sum, (x, y)| sum + x.min(*y))
    }
    fn merge(&mut self, a: usize, b: usize, sizes: &[i32]) {
        let (sa, sb) = (sizes[a] as f32, sizes[b] as f32);
        let total = (sizes[a] + sizes[b]) as f32;
        for i in 0..self.size {
            let both = (self.v[a * self.size + i] * sa + self.v[b * self.size + i] * sb) / total;
            self.v[a * self.size + i] = both;
            self.v[b * self.size + i] = both;
        }
    }
}

struct Look {
    color: Option<Histograms>,
    texture: Histograms,
    boxes: Vec<Rect>,
    sizes: Vec<i32>,
    pixels: i32,
}

impl Look {
    fn similarity(&self, a: usize, b: usize) -> f32 {
        let part = |x: i32| (1.0 - x as f32 / self.pixels as f32).clamp(0.0, 1.0);
        let together = self.sizes[a] + self.sizes[b];
        let fill = part(self.boxes[a].union(self.boxes[b]).area() - together);
        let (texture, size) = (self.texture.similarity(a, b), part(together));
        match &self.color {
            Some(color) => 0.25 * color.similarity(a, b) + 0.25 * fill + 0.25 * texture + 0.25 * size,
            None => (0.3333 * fill + 0.3333 * texture + 0.3333 * size) / (0.3333f32 + 0.3333 + 0.3333),
        }
    }
    fn merge(&mut self, a: usize, b: usize) {
        if let Some(color) = &mut self.color {
            color.merge(a, b, &self.sizes);
        }
        self.texture.merge(a, b, &self.sizes);
        self.boxes[a] = self.boxes[a].union(self.boxes[b]);
        self.boxes[b] = self.boxes[a];
        self.sizes[a] += self.sizes[b];
        self.sizes[b] = self.sizes[a];
    }
}

/// glibc's rand() without a seed, which decides the order of areas
struct Random {
    v: Vec<u32>,
}

impl Random {
    fn new() -> Self {
        let mut v = vec![1u32];
        for i in 1..31 {
            v.push((16807 * v[i - 1] as u64 % 2147483647) as u32);
        }
        for i in 31..34 {
            v.push(v[i - 31]);
        }
        let mut random = Random { v };
        for _ in 34..344 {
            random.step();
        }
        random
    }
    fn step(&mut self) -> u32 {
        let n = self.v.len();
        self.v.push(self.v[n - 3].wrapping_add(self.v[n - 31]));
        self.v[n]
    }
    fn next(&mut self) -> f64 {
        (self.step() >> 1) as f64 / 2147483647.0
    }
}

/// Joins the most similar neighbours until one is left; every step is an area
fn group(mut look: Look, neighbours: &[bool], count: usize, random: &mut Random, out: &mut Vec<(f64, Rect)>) {
    #[derive(Clone, Copy)]
    struct Region {
        id: usize,
        level: i32,
        rect: Rect,
    }
    let mut regions: Vec<Region> = (0..count).map(|id| Region { id, level: 1, rect: look.boxes[id] }).collect();
    let mut pairs: Vec<(f32, usize, usize)> = vec![];
    for i in 0..count {
        for j in i + 1..count {
            if neighbours[i * count + j] {
                pairs.push((look.similarity(i, j), i, j));
            }
        }
    }
    loop {
        sort(&mut pairs, &|a, b| a.0 < b.0);
        let Some((_, from, to)) = pairs.pop() else { break };
        let (a, b) = (regions[from], regions[to]);
        regions.push(Region { id: a.id.min(b.id), level: a.level.max(b.level) + 1, rect: a.rect.union(b.rect) });
        look.merge(a.id, b.id);
        let mut around: Vec<usize> = vec![];
        pairs.retain(|&(_, x, y)| {
            let hit = x == from || y == from || x == to || y == to;
            if hit {
                let other = if x == from || x == to { y } else { x };
                if !around.contains(&other) {
                    around.push(other);
                }
            }
            !hit
        });
        let new = regions.len() - 1;
        pairs.extend(around.iter().map(|&other| (look.similarity(regions[new].id, regions[other].id), new, other)));
    }
    out.extend(regions.iter().map(|region| (random.next() * region.level as f64, region.rect)));
}

fn search(rgb: &[[u8; 3]], w: usize, h: usize, k: i32, step: i32, sigma: f64) -> Vec<Rect> {
    // Both color versions at once; what they share is only the order, which comes after
    let images = [to_hsv(rgb), to_lab(rgb)];
    let prepared = std::thread::scope(|scope| {
        let jobs = images.each_ref().map(|image| {
            scope.spawn(move || {
                let plane = |c: usize| Plane { w, h, v: image.iter().map(|p| p[c]).collect::<Vec<u8>>() };
                (edges(&blur(image, w, h, sigma), w, h), [0, 1, 2].map(|c| directions(&plane(c))))
            })
        });
        jobs.map(|job| job.join().unwrap())
    });
    let mut random = Random::new();
    let mut all = vec![];
    for (image, (edges, textures)) in images.iter().zip(&prepared) {
        for i in 0..3 {
            let (map, count) = segments(edges.clone(), w * h, (k + step * i) as f32);
            let mut sizes = vec![0; count];
            let mut corners = vec![(i32::MAX, i32::MAX, 0, 0); count];
            let mut neighbours = vec![false; count * count];
            let mut color = vec![0f32; count * 75];
            let mut texture = vec![0u32; count * 240];
            for y in 0..h {
                for x in 0..w {
                    let at = y * w + x;
                    let s = map[at] as usize;
                    sizes[s] += 1;
                    let c = &mut corners[s];
                    *c = (c.0.min(x as i32), c.1.min(y as i32), c.2.max(x as i32), c.3.max(y as i32));
                    if x > 0 && y > 0 {
                        for other in [at - 1, at - w, at - w - 1] {
                            let o = map[other] as usize;
                            neighbours[s * count + o] = true;
                            neighbours[o * count + s] = true;
                        }
                    }
                    for c in 0..3 {
                        color[s * 75 + c * 25 + image[at][c] as usize * 25 / 256] += 1.0;
                        for d in 0..8 {
                            texture[s * 240 + (c * 8 + d) * 10 + textures[c][d][at] as usize] += 1;
                        }
                    }
                }
            }
            for s in 0..count {
                let total = (sizes[s] * 3) as f32;
                color[s * 75..][..75].iter_mut().for_each(|x| *x /= total);
            }
            let texture = texture.iter().enumerate().map(|(i, &x)| x as f32 / (sizes[i / 240] * 24) as f32).collect();
            let boxes: Vec<Rect> = corners.iter().map(|c| Rect { x: c.0, y: c.1, w: c.2 - c.0 + 1, h: c.3 - c.1 + 1 }).collect();
            let plain = Look { color: None, texture: Histograms { size: 240, v: texture }, boxes, sizes, pixels: (w * h) as i32 };
            let colored = Look {
                color: Some(Histograms { size: 75, v: color }),
                texture: plain.texture.clone(),
                boxes: plain.boxes.clone(),
                sizes: plain.sizes.clone(),
                pixels: plain.pixels,
            };
            group(colored, &neighbours, count, &mut random, &mut all);
            group(plain, &neighbours, count, &mut random, &mut all);
        }
    }
    sort(&mut all, &|a, b| a.0 < b.0);
    let mut seen = HashSet::new();
    all.into_iter().map(|(_, rect)| rect).filter(|rect| seen.insert(*rect)).collect()
}

/// The largest areas first, without those that are nearly the same as one before
fn without_overlaps(mut rects: Vec<Rect>) -> Vec<Rect> {
    rects.sort_by_key(|rect| std::cmp::Reverse(rect.w as i64 * rect.h as i64));
    let mut keep: Vec<Rect> = vec![];
    for rect in rects {
        let same = |other: &Rect| {
            let w = ((rect.x + rect.w).min(other.x + other.w) - rect.x.max(other.x)).max(0) as i64;
            let h = ((rect.y + rect.h).min(other.y + other.h) - rect.y.max(other.y)).max(0) as i64;
            let all = rect.w as i64 * rect.h as i64 + other.w as i64 * other.h as i64 - w * h;
            all > 0 && (w * h) as f64 / all as f64 >= 0.7
        };
        if !keep.iter().any(same) {
            keep.push(rect);
        }
    }
    keep
}

pub fn run(args: &[String]) -> Result<()> {
    let mut path = "/tmp/quickshell/media/screenshot/image".to_string();
    let (mut min, mut max) = ((200, 100), (i32::MAX, i32::MAX));
    let mut hyprctl = false;
    let mut args = args.iter();
    while let Some(arg) = args.next() {
        let mut value = || args.next().ok_or("missing value");
        match arg.as_str() {
            "-i" | "--image" => path = value()?.clone(),
            "--min-width" => min.0 = value()?.parse()?,
            "--min-height" => min.1 = value()?.parse()?,
            "--max-width" => max.0 = value()?.parse()?,
            "--max-height" => max.1 = value()?.parse()?,
            "--hyprctl" => hyprctl = true,
            other => return Err(format!("unknown option {other}").into()),
        }
    }
    let picture = pictures::open(&path)?.into_rgb8();
    let (w, h) = (picture.width() as usize, picture.height() as usize);
    const FACTOR: f64 = 0.1;
    let (nw, nh) = ((w as f64 * FACTOR) as usize, (h as f64 * FACTOR) as usize);
    if nw < 16 || nh < 16 {
        return Err("too small".into());
    }
    let small = shrink(picture.as_raw(), w, h, nw, nh);
    let scaled = |x: i32| (x as f64 / FACTOR) as i32;
    let rects = search(&small, nw, nh, 3000, 50, 0.6f32 as f64)
        .into_iter()
        .map(|r| Rect { x: scaled(r.x), y: scaled(r.y), w: scaled(r.w), h: scaled(r.h) })
        .filter(|r| *r != Rect { x: 0, y: 0, w: w as i32, h: h as i32 })
        .filter(|r| r.w > min.0 && r.h > min.1 && r.w < max.0 && r.h < max.1)
        .collect();
    let list: Vec<String> = without_overlaps(rects)
        .iter()
        .map(|r| {
            if hyprctl {
                format!(r#"{{"at": [{}, {}], "size": [{}, {}]}}"#, r.x, r.y, r.w, r.h)
            } else {
                format!(r#"{{"x": {}, "y": {}, "width": {}, "height": {}}}"#, r.x, r.y, r.w, r.h)
            }
        })
        .collect();
    println!("[{}]", list.join(", "));
    Ok(())
}
