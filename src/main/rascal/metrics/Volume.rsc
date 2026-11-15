module metrics::Volume

import metrics::Utilities;

import IO;
import String;
import List;

public int volumeRank = 0;

public map[str, int] computeVolume(list[loc] files) {
    map[str, int] totals = ("code": 0, "comment": 0, "blank": 0, "total": 0);
    for (loc f <- files) {
        map[str, int] counts = processFile(f);
        totals = mergeCounts(totals, counts);
    }
    return totals;
}

public map[str, int] processFile(loc file) {
    tuple[list[str] codeLines, int code, int comment, int blank, int total] res =
        classifyLines(readFileLines(file));
    return (
        "code"    : res.code,
        "comment" : res.comment,
        "blank"   : res.blank,
        "total"   : res.total
    );
}

private map[str, int] mergeCounts(map[str, int] a, map[str, int] b) {
    return (
        "code"    : a["code"]    + b["code"],
        "comment" : a["comment"] + b["comment"],
        "blank"   : a["blank"]   + b["blank"],
        "total"   : a["total"]   + b["total"]
    );
}

public int calculateVolumeRank(int linesOfCode) {
    if (linesOfCode <= 66000)   return 2;
    if (linesOfCode <= 246000)  return 1;
    if (linesOfCode <= 665000)  return 0;
    if (linesOfCode <= 1310000) return -1;
    return -2;
}
