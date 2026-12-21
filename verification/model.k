import std;
import template_partial from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var reg = template_partial::Registry { .. };
    assert(template_partial::register_partial(reg, "d0", "X"));
    assert(template_partial::register_partial(reg, "d1", "{{> d0}}"));
    assert(template_partial::register_partial(reg, "d2", "{{> d1}}"));
    assert(template_partial::register_partial(reg, "cyc", "{{> cyc}}"));
    assert(template_partial::register_partial(reg, "miss", "{{> ghost}}"));

    var idx: i64 = 0;
    for entry_i in 5 {
        for max_d in 0..4 {
            let name = if entry_i == 0 { "d0" } else if entry_i == 1 { "d1" } else if entry_i == 2 { "d2" } else if entry_i == 3 { "cyc" } else { "miss" };
            let expected = entry_i <= 2 && entry_i <= max_d;
            var out = template_partial::PartialOut { .. };
            let rc = template_partial::load_partial(reg, name, max_d, out);
            let actual = rc == 0;
            let post = if expected {
                out.text[..] == "X" && out.includes == entry_i
            } else {
                out.text[..] == "" && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }

    // Exercise has_partial, render_inline, update_partial, remove_partial
    var out2 = template_partial::PartialOut { .. };
    let rc_in = template_partial::render_inline(reg, "[{{> d0}}]", 2, out2);
    law(idx, true, rc_in == 0, out2.text[..] == "[X]" && out2.includes == 1);
    idx += 1;

    let upd = template_partial::update_partial(reg, "d0", "Y");
    let rc_u = template_partial::load_partial(reg, "d1", 2, out2);
    law(idx, true, upd && rc_u == 0, out2.text[..] == "Y");
    idx += 1;

    let rem = template_partial::remove_partial(reg, "d0");
    let gone = !template_partial::has_partial(reg, "d0");
    law(idx, true, rem && gone, gone);
}
