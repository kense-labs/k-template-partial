namespace template_partial_core;

import std;

inline fn is_space(b: u8) -> bool {
    return b == 32 || b == 9 || b == 13 || b == 10;
}

inline fn trim_ascii(s: const u8[:]) -> const u8[:] {
    var lo: i64 = 0;
    var hi: i64 = s.len;
    while lo < hi && is_space(s[lo]) { lo += 1; }
    while hi > lo && is_space(s[hi - 1]) { hi -= 1; }
    return s[lo..hi];
}

inline fn find_include(src: const u8[:], from: i64) -> i64, i64, i64, bool {
    let n = src.len;
    var i = from;
    while i + 3 <= n {
        if src[i] == 123 && src[i + 1] == 123 && src[i + 2] == 62 {
            var j = i + 3;
            while j + 1 < n {
                if src[j] == 125 && src[j + 1] == 125 {
                    if j == i + 3 {
                        return i, 0, 0, false;
                    }
                    return i, j, j + 2, true;
                }
                j += 1;
            }
            return i, 0, 0, false;
        }
        i += 1;
    }
    return 0, 0, 0, false;
}
