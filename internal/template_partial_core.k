namespace template_partial_core;

import std;

fn find_include(src: const u8[:], from: i64) -> i64, i64, i64, bool {
    let rel = find(src[from..], "{{>");
    if rel < 0 {
        return 0, 0, 0, false;
    }
    let st = from + rel;
    let close = find(src[st + 3..], "}}");
    if close <= 0 {
        return st, 0, 0, false;
    }
    return st, st + 3 + close, st + 5 + close, true;
}
