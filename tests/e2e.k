import std;
import template_partial from "..";

fn main() {
    var reg = template_partial::Registry { .. };
    assert(template_partial::register_partial(reg, "page", "[{{> hdr}}]"));
    assert(template_partial::register_partial(reg, "hdr", "Title:{{> sub}}"));
    assert(template_partial::register_partial(reg, "sub", "K"));
    assert(template_partial::register_partial(reg, "loop", "({{> loop}})"));

    var out = template_partial::PartialOut { .. };
    assert(template_partial::load_partial(reg, "page", 4, out) == 0);
    assert(out.text[..] == "[Title:K]" && out.includes == 2);

    // Cycle caught by depth budget
    let rc_c = template_partial::load_partial(reg, "loop", 3, out);
    assert(rc_c == 2 && template_partial::partial_diagnostic(rc_c) == "recursion_depth_exceeded");
    print("E2E OK");
}
