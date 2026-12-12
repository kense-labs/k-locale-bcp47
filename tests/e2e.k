import std;
import locale_bcp47 from "..";
fn main() {
    var a = locale_bcp47::Tag { .. }; var b = locale_bcp47::Tag { .. };
    assert(locale_bcp47::parse_tag("zH-hANT-tw-u-nu-hanidec", a) == 0 && !a.rtl);
    var chain = str(""); locale_bcp47::fallback(a, chain);
    assert(chain[..] == "zh-Hant-TW-u-nu-hanidec>zh-Hant-TW-u-nu>zh-Hant-TW>zh-Hant>zh>und");
    assert(locale_bcp47::parse_tag("ar-eg", b) == 0 && b.rtl);
    let labels = ["save", "email", "name"];
    var reading = str("");
    for i in 3 { let ix = locale_bcp47::visual_index(b, i, 3); assert(ix == 2 - i); } locale_bcp47::reading_order(b, labels[..], reading);
    assert(reading[..] == "name email save" && locale_bcp47::arrow(b, 1, 3, true) == 0 && locale_bcp47::arrow(a, 1, 3, true) == 2);
    assert(locale_bcp47::bcp47_diagnostic(locale_bcp47::parse_tag("sl-rozaj-ROZAJ", b)) == "repeated variant" && b.rtl);
    assert(locale_bcp47::parse_tag("en-a-aa-A-bb", b) == 4 && b.rtl);
    assert(locale_bcp47::parse_tag("ar-Latn-001", a) == 0 && !a.rtl);
    assert(locale_bcp47::parse_tag("x-private", a) == 0);
    var missing = str(""); locale_bcp47::fallback(a, missing); assert(missing[..] == "x-private>und");
    print("E2E OK");
}
