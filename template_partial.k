namespace template_partial;

import std;
import .internal.template_partial_core;

struct PartialDef {
    name: u8[..23] = "",
    body: u8[..63] = "",
}

struct Registry {
    defs:  PartialDef[8] = [PartialDef { .. }; 8],
    count: i64           = 0,
}

struct PartialOut {
    text:     u8[..255] = "",
    includes: i64       = 0,
}

inline fn partial_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "partial_not_found"; }
    if rc == 2 { return "recursion_depth_exceeded"; }
    return "output_overflow";
}

fn register_partial(reg: Registry&, name: const u8[:], body: const u8[:]) -> bool {
    if reg.count >= 8 || name.len == 0 || name.len > 23 || body.len > 63 {
        return false;
    }
    reg.defs[(reg.count) & 7] = PartialDef { name: name, body: body };
    reg.count += 1;
    return true;
}

inline fn find_def(reg: Registry&, name: const u8[:]) -> i64 {
    for i in reg.count {
        if reg.defs[(i) & 7].name[..] == name {
            return i;
        }
    }
    return -1;
}

inline fn has_partial(reg: Registry&, name: const u8[:]) -> bool {
    return find_def(reg, name) >= 0;
}

fn update_partial(reg: Registry&, name: const u8[:], body: const u8[:]) -> bool {
    if name.len == 0 || name.len > 23 || body.len > 63 {
        return false;
    }
    let idx = find_def(reg, name);
    if idx >= 0 {
        reg.defs[idx & 7].body = body;
        return true;
    }
    return register_partial(reg, name, body);
}

fn remove_partial(reg: Registry&, name: const u8[:]) -> bool {
    let idx = find_def(reg, name);
    if idx < 0 {
        return false;
    }
    let last = reg.count - 1;
    if idx != last {
        reg.defs[idx & 7] = reg.defs[last & 7];
    }
    reg.count = last;
    return true;
}

fn render_inline(reg: Registry&, tpl: const u8[:], max_depth: i64, out: PartialOut&) -> i64 {
    out.text = "";
    out.includes = 0;
    if tpl.len > 255 {
        return 3;
    }
    var cur: u8[..255] = tpl;
    var depth: i64 = 0;
    var inc_cnt: i64 = 0;

    while true {
        let st, name_end, after, ok = template_partial_core::find_include(cur[..], 0);
        if !ok {
            break;
        }
        depth += 1;
        if depth > max_depth {
            return 2;
        }
        let target = template_partial_core::trim_ascii(cur[(st + 3)..name_end]);
        let tid = find_def(reg, target);
        if tid < 0 {
            return 1;
        }
        let body = reg.defs[tid & 7].body[..];
        let new_len = st + body.len + (cur.len - after);
        if new_len > 255 {
            return 3;
        }
        var next_buf: u8[..255] = "";
        next_buf.append(cur[0..st]);
        next_buf.append(body);
        next_buf.append(cur[after..cur.len]);
        cur = next_buf;
        inc_cnt += 1;
    }
    out.text = cur;
    out.includes = inc_cnt;
    return 0;
}

fn load_partial(reg: Registry&, entry_name: const u8[:], max_depth: i64, out: PartialOut&) -> i64 {
    out.text = "";
    out.includes = 0;
    let root_id = find_def(reg, entry_name);
    if root_id < 0 {
        return 1;
    }
    return render_inline(reg, reg.defs[root_id & 7].body[..], max_depth, out);
}
