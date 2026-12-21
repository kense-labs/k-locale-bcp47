namespace locale_bcp47;
import std;
struct Tag { bytes: u8[255] = [0; 255], size: i64 = 0, rtl: bool = false, }
inline fn bcp47_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid subtag", "invalid language", "repeated variant", "invalid extension"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
inline fn alpha(s: const u8[:]) -> bool {
    for c in s { if c < 97 || c > 122 { return false; } } return true;
}
inline fn digits(s: const u8[:]) -> bool {
    for c in s { if c < 48 || c > 57 { return false; } } return true;
}
inline fn parse_tag(raw: const u8[:], out: Tag&) -> i64 {
    let rlen = raw.len;
    if rlen < 1 || rlen > 255 { return 1; }
    var next = Tag { size: rlen, .. };
    var starts: i64[128] = [0; 128]; var lens: i64[128] = [0; 128];
    var n:      i64      = 0; var seg_start: i64 = 0;
    let nb = next.bytes[0..rlen];
    for idx in rlen {
        let c = raw[idx];
        if c == 45 {
            let slen = idx - seg_start;
            if slen == 0 || slen > 8 || n >= 128 { return 1; }
            starts[n] = seg_start; lens[n] = slen; n += 1; seg_start = idx + 1;
            nb[idx] = 45;
        } else {
            let lo: u8 = if c >= 65 && c <= 90 { c + 32 } else { c };
            if !(lo >= 97 && lo <= 122) && !(lo >= 48 && lo <= 57) { return 1; }
            nb[idx] = lo;
        }
    }
    let last_len = rlen - seg_start;
    if last_len == 0 || last_len > 8 || n >= 128 { return 1; }
    starts[n] = seg_start; lens[n] = last_len; n += 1;
    let lang = nb[starts[0]..starts[0] + lens[0]];
    if lang == "x" { if n < 2 { return 4; } out = next; return 0; }
    if lang.len < 2 || !alpha(lang) { return 2; }
    next.rtl = lang == "ar" || lang == "fa" || lang == "he" || lang == "ur" || lang == "ps" || lang == "yi" || lang == "dv";
    var i = 1;
    if lang.len <= 3 { while i < n && i <= 3 && lens[i] == 3 && alpha(nb[starts[i]..starts[i] + 3]) { i += 1; } }
    if i < n && lens[i] == 4 && alpha(nb[starts[i]..starts[i] + 4]) {
        let s0 = starts[i]; let script = nb[s0..s0 + 4];
        next.rtl = script == "arab" || script == "hebr" || script == "thaa" || script == "syrc" || script == "nkoo" || script == "adlm";
        nb[s0] -= 32; i += 1;
    }
    if i < n && ((lens[i] == 2 && alpha(nb[starts[i]..starts[i] + 2])) || (lens[i] == 3 && digits(nb[starts[i]..starts[i] + 3]))) {
        let r0 = starts[i]; let rl = lens[i];
        for k in rl { let ch = nb[r0 + k]; nb[r0 + k] = if ch >= 97 { ch - 32 } else { ch }; }
        i += 1;
    }
    let first = i;
    while i < n && (lens[i] >= 5 || (lens[i] == 4 && nb[starts[i]] <= 57)) {
        let cur = nb[starts[i]..starts[i] + lens[i]];
        for j in i - first { let f = first + j; if nb[starts[f]..starts[f] + lens[f]] == cur { return 3; } }
        i += 1;
    }
    var seen: bool[128] = [false; 128];
    while i < n {
        if lens[i] != 1 || i + 1 >= n { return 4; }
        let id = nb[starts[i]];
        if id == 120 { break; }
        if seen[id & 127] || lens[i + 1] < 2 { return 4; }
        seen[id & 127] = true;
        i += 1; while i < n && lens[i] >= 2 { i += 1; }
    }
    out = next; return 0;
}
inline fn fallback(tag: const Tag&, out: u8[>..]&) {
    var end = tag.size;
    if end > 255 { end = 255; }
    while end > 0 {
        let label = tag.bytes[0..end]; out.append(label); if label == "und" { return; }
        out.append(">");
        while end > 0 && tag.bytes[end - 1] != 45 { end -= 1; }
        if end > 0 { end -= 1; }
        while end == 1 || (end >= 2 && tag.bytes[end - 2] == 45) { end = max(0, end - 2); }
    }
    out.append("und");
}
inline fn visual_index(tag: const Tag&, logical: i64, count: i64) -> i64 {
    if logical < 0 || logical >= count { return -1; }
    return if tag.rtl { count - 1 - logical } else { logical };
}
inline fn arrow(tag: const Tag&, logical: i64, count: i64, right: bool) -> i64 {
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
