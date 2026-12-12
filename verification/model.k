import std;
import locale_bcp47 from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let langs = ["en", "AR", "he", "2b", "k", ""];
    let suffix = ["", "-us", "-419", "-Latn-GB", "-x-foo", "-u-ca", "-", "-u", "-1a", "--gb", "-u-x", "-x"];
    let forms = ["", "-US", "-419", "-Latn-GB", "-x-foo", "-u-ca"];
    let lower = ["en", "ar", "he"];
    var k = 0;
    for i in langs.len { for j in suffix.len {
        let raw = str(langs[i], suffix[j]); var tag = locale_bcp47::Tag { size: 17, rtl: true, .. };
        let rc = locale_bcp47::parse_tag(raw, tag);
        let want = i < 3 && j < 6;
        var ok = tag.size == 17 && tag.rtl;
        if want { let expected = str(lower[i], forms[j]); ok = tag.bytes[0..tag.size] == expected[..] && tag.rtl == (i != 0 && j != 3); }
        law(k, want, rc == 0, ok); k += 1;
    } }
}
