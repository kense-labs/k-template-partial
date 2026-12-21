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

fn partial_diagnostic(rc: i64) -> const u8[:] {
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

fn find_def(reg: Registry&, name: const u8[:]) -> i64 {
    for i in reg.count {
        if reg.defs[(i) & 7].name[..] == name {
            return i;
        }
    }
    return -1;
}

fn load_partial(reg: Registry&, entry_name: const u8[:], max_depth: i64, out: PartialOut&) -> i64 {
    out = PartialOut { .. };
    let root_id = find_def(reg, entry_name);
    if root_id < 0 {
        return 1;
    }
    var cur = str(reg.defs[(root_id) & 7].body[..]);
    var depth:   i64 = 0;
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
        let target = trim(template_partial_core::_k_sub(cur, st + 3, name_end));
        let tid = find_def(reg, target);
        if tid < 0 {
            return 1;
        }
        var next_buf = str(template_partial_core::_k_sub(cur, 0, st));
        next_buf.append(reg.defs[(tid) & 7].body[..]);
        next_buf.append(template_partial_core::_k_sub(cur, after, cur.len));
        if next_buf.len > 255 {
            return 3;
        }
        cur = copy(next_buf);
        inc_cnt += 1;
    }
    out = PartialOut { text: cur[..], includes: inc_cnt };
    return 0;
}
