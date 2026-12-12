namespace locale_bcp47;
import std;
struct Tag { bytes: u8[255] = [0; 255], size: i64 = 0, rtl: bool = false, }
fn bcp47_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid subtag", "invalid language", "repeated variant", "invalid extension"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
fn alpha(s: const u8[:]) -> bool {
    for c in s { if c < 97 || c > 122 { return false; } } return true;
}
fn digits(s: const u8[:]) -> bool {
    for c in s { if c < 48 || c > 57 { return false; } } return true;
}
fn parse_tag(raw: const u8[:], out: Tag&) -> i64 {
    if raw.len < 1 || raw.len > 255 { return 1; }
    var next = Tag { size: raw.len, .. };
    for i in raw.len { next.bytes[i] = raw[i]; }
    to_lower(next.bytes[0..raw.len]);
    let parts = split(next.bytes[0..raw.len], 45); let n = parts.len;
    for s in parts {
        if s.len == 0 || s.len > 8 { return 1; }
        for c in s { if !(c >= 97 && c <= 122) && !(c >= 48 && c <= 57) { return 1; } }
    }
    let lang = parts[0];
    if lang == "x" { if n < 2 { return 4; } out = next; return 0; }
    if lang.len < 2 || !alpha(lang) { return 2; }
    next.rtl = lang == "ar" || lang == "fa" || lang == "he" || lang == "ur" || lang == "ps" || lang == "yi" || lang == "dv";
    var i = 1; var pos = lang.len + 1;
    if lang.len <= 3 { while i < n && i <= 3 && parts[i].len == 3 && alpha(parts[i]) { i += 1; pos += 4; } }
    if i < n && parts[i].len == 4 && alpha(parts[i]) {
        let script = parts[i]; next.rtl = script == "arab" || script == "hebr" || script == "thaa" || script == "syrc" || script == "nkoo" || script == "adlm";
        to_upper(next.bytes[pos..pos + 1]); i += 1; pos += 5;
    }
    if i < n && ((parts[i].len == 2 && alpha(parts[i])) || (parts[i].len == 3 && digits(parts[i]))) {
        to_upper(next.bytes[pos..pos + parts[i].len]); i += 1;
    }
    let first = i;
    while i < n && (parts[i].len >= 5 || (parts[i].len == 4 && parts[i][0] <= 57)) {
        for j in i - first { if parts[first + j] == parts[i] { return 3; } } i += 1;
    }
    var seen: bool[128] = [false; 128];
    while i < n {
        if parts[i].len != 1 || i + 1 >= n { return 4; }
        if parts[i] == "x" { break; }
        let id = parts[i][0]; if seen[id] || parts[i + 1].len < 2 { return 4; } seen[id] = true;
        i += 1; while i < n && parts[i].len >= 2 { i += 1; }
    }
    out = next; return 0;
}
fn fallback(tag: const Tag&, out: u8[>..]&) {
    var end = tag.size;
    while end > 0 {
        let label = tag.bytes[0..end]; out.append(label); if label == "und" { return; }
        out.append(">");
        while end > 0 && tag.bytes[end - 1] != 45 { end -= 1; }
        if end > 0 { end -= 1; }
        while end == 1 || (end >= 2 && tag.bytes[end - 2] == 45) { end = max(0, end - 2); }
    }
    out.append("und");
}
fn visual_index(tag: const Tag&, logical: i64, count: i64) -> i64 {
    if logical < 0 || logical >= count { return -1; }
    return if tag.rtl { count - 1 - logical } else { logical };
}
fn arrow(tag: const Tag&, logical: i64, count: i64, right: bool) -> i64 {
    let at = visual_index(tag, logical, count); if at < 0 { return -1; }
    let next = if right { min(at + 1, count - 1) } else { max(at - 1, 0) };
    return visual_index(tag, next, count);
}
// Display labels arrive in physical left-to-right order.
fn reading_order(tag: const Tag&, labels: const u8[:][:], out: u8[>..]&) {
    for i in labels.len {
        if i > 0 { out.append(" "); }
        out.append(labels[visual_index(tag, i, labels.len)]);
    }
}
