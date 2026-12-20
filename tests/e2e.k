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

    // Invalid register, missing root/target partial, unclosed include, output overflow & diagnostic
    assert(!template_partial::register_partial(reg, "", "x"));
    assert(template_partial::load_partial(reg, "none", 4, out) == 1);
    assert(template_partial::register_partial(reg, "badref", "{{> ghost}}"));
    assert(template_partial::load_partial(reg, "badref", 4, out) == 1);
    assert(template_partial::register_partial(reg, "unclosed", "{{> open"));
    assert(template_partial::load_partial(reg, "unclosed", 4, out) == 0 && out.includes == 0);
    assert(template_partial::register_partial(reg, "grow", "01234567890123456789012345678901234567890123456789{{> grow}}"));
    let rc_o = template_partial::load_partial(reg, "grow", 10, out);
    assert(rc_o == 3 && template_partial::partial_diagnostic(rc_o) == "output_overflow");
    print("E2E OK");
}
