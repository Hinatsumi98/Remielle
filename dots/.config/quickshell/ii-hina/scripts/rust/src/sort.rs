//! std::sort as libstdc++ does it. The area finder depends on the order of equal items.

pub fn sort<T: Copy>(v: &mut [T], less: &impl Fn(&T, &T) -> bool) {
    if v.len() < 2 {
        return;
    }
    let depth = 2 * v.len().ilog2();
    introsort(v, depth, less);
    let n = v.len().min(16);
    for i in 1..n {
        let item = v[i];
        if less(&item, &v[0]) {
            v.copy_within(0..i, 1);
            v[0] = item;
        } else {
            insert(v, i, less);
        }
    }
    for i in n..v.len() {
        insert(v, i, less);
    }
}

fn insert<T: Copy>(v: &mut [T], mut i: usize, less: &impl Fn(&T, &T) -> bool) {
    let item = v[i];
    while i > 0 && less(&item, &v[i - 1]) {
        v[i] = v[i - 1];
        i -= 1;
    }
    v[i] = item;
}

fn introsort<T: Copy>(mut v: &mut [T], mut depth: u32, less: &impl Fn(&T, &T) -> bool) {
    while v.len() > 16 {
        if depth == 0 {
            v.sort_by(|a, b| {
                if less(a, b) {
                    std::cmp::Ordering::Less
                } else if less(b, a) {
                    std::cmp::Ordering::Greater
                } else {
                    std::cmp::Ordering::Equal
                }
            });
            return;
        }
        depth -= 1;
        let (a, b, c) = (1, v.len() / 2, v.len() - 1);
        let middle = if less(&v[a], &v[b]) {
            if less(&v[b], &v[c]) {
                b
            } else if less(&v[a], &v[c]) {
                c
            } else {
                a
            }
        } else if less(&v[a], &v[c]) {
            a
        } else if less(&v[b], &v[c]) {
            c
        } else {
            b
        };
        v.swap(0, middle);
        let pivot = v[0];
        let (mut first, mut last) = (1, v.len());
        loop {
            while less(&v[first], &pivot) {
                first += 1;
            }
            last -= 1;
            while less(&pivot, &v[last]) {
                last -= 1;
            }
            if first >= last {
                break;
            }
            v.swap(first, last);
            first += 1;
        }
        let (left, right) = v.split_at_mut(first);
        introsort(right, depth, less);
        v = left;
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn sorts() {
        let mut seed = 7u32;
        for n in [0, 1, 2, 15, 16, 17, 100, 5000] {
            let mut v: Vec<u32> = (0..n).map(|_| { seed = seed.wrapping_mul(1103515245).wrapping_add(12345); seed >> 24 }).collect();
            let mut right = v.clone();
            right.sort();
            super::sort(&mut v, &|a, b| a < b);
            assert_eq!(v, right);
        }
    }
}
