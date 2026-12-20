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
}
