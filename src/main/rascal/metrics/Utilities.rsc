module metrics::Utilities

import IO;
import List;
import Set;
import String;
import Map;
import util::Math;
import util::FileSystem;

import lang::java::m3::Core;
import lang::java::m3::AST;

public loc findProject(str folderName) {
    loc cwd = resolveLocation(|cwd:///|);
    for (loc dir <- [cwd, cwd.parent], isDirectory(dir + folderName)) {
        return dir + folderName;
    }
    throw "Project folder \'<folderName>\' not found in <cwd> or <cwd.parent>";
}

public tuple[list[loc] files, list[Declaration] asts] loadProjectData(loc projectLocation) {
    loc resolvedProject = resolveLocation(projectLocation);
    list[loc] javaFiles = sort([resolveLocation(f) | loc f <- find(resolvedProject, "java"), isFile(f)]);
    set[Declaration] astSet = createAstsFromDirectory(resolvedProject, false);
    return <javaFiles, toList(astSet)>;
}

public list[Declaration] getASTs(loc projectLocation) {
    loc resolvedProject = resolveLocation(projectLocation);
    return toList(createAstsFromDirectory(resolvedProject, false));
}

public list[loc] getJavaFiles(loc projectLocation) {
    loc resolvedProject = resolveLocation(projectLocation);
    return sort([resolveLocation(f) | loc f <- find(resolvedProject, "java"), isFile(f)]);
}

private int countQuotes(str s) =
    size(findAll(replaceAll(replaceAll(replaceAll(s, "\\\\", ""), "\\\"", ""), "\'\"\'", ""), "\""));

public tuple[list[str] codeLines, int code, int comment, int blank, int total] classifyLines(list[str] lines) {
    list[str] cleanCodeLines = [];
    int code = 0;
    int comment = 0;
    int blank = 0;
    bool inBlock = false;

    for (str line <- lines) {
        str t = trim(line);
        if (t == "") {
            if (inBlock) comment += 1;
            else blank += 1;
            continue;
        }

        if (inBlock) {
            int closeIdx = findFirst(t, "*/");
            if (closeIdx == -1) {
                comment += 1;
                continue;
            } else {
                inBlock = false;
                t = trim(substring(t, closeIdx + 2));
                if (t == "") {
                    comment += 1;
                    continue;
                }
            }
        }

        while (contains(t, "/*")) {
            int openIdx = findFirst(t, "/*");
            str before = substring(t, 0, openIdx);
            if (findFirst(before, "//") != -1 || countQuotes(before) % 2 == 1) {
                break;
            }
            str afterOpen = substring(t, openIdx + 2);
            int closeIdx = findFirst(afterOpen, "*/");
            if (closeIdx != -1) {
                t = trim(before + " " + substring(afterOpen, closeIdx + 2));
            } else {
                inBlock = true;
                t = trim(before);
                break;
            }
        }

        if (t == "" || startsWith(t, "//")) {
            comment += 1;
            continue;
        }

        int slashIdx = findFirst(t, "//");
        if (slashIdx != -1) {
            str beforeSlash = substring(t, 0, slashIdx);
            if (countQuotes(beforeSlash) % 2 == 0) {
                t = trim(beforeSlash);
            }
        }

        if (t != "") {
            code += 1;
            cleanCodeLines += [t];
        } else {
            comment += 1;
        }
    }

    return <cleanCodeLines, code, comment, blank, size(lines)>;
}

public list[str] extractCleanCodeLines(loc location) {
    return classifyLines(readFileLines(location)).codeLines;
}

public int calculateProjectRiskRank(num moderatePct, num highPct, num veryHighPct) {
    if (moderatePct <= 25 && highPct == 0 && veryHighPct == 0)
        return 2;
    if (moderatePct <= 30 && highPct <= 5 && veryHighPct == 0)
        return 1;
    if (moderatePct <= 40 && highPct <= 10 && veryHighPct == 0)
        return 0;
    if (moderatePct <= 50 && highPct <= 15 && veryHighPct <= 5)
        return -1;
    return -2;
}

public int totalRiskUnits(map[str, int] riskCounts) {
    return riskCounts["low"] + riskCounts["moderate"] + riskCounts["high"] + riskCounts["veryHigh"];
}

public map[str, int] calculatePercentages(map[str, int] riskCounts) {
    int total = totalRiskUnits(riskCounts);
    if (total == 0) {
        return resetCounts();
    }

    int lowPct      = round((riskCounts["low"]      * 100.0) / total);
    int moderatePct = round((riskCounts["moderate"] * 100.0) / total);
    int highPct     = round((riskCounts["high"]     * 100.0) / total);
    int veryHighPct = round((riskCounts["veryHigh"] * 100.0) / total);

    return (
        "low"      : lowPct,
        "moderate" : moderatePct,
        "high"     : highPct,
        "veryHigh" : veryHighPct
    );
}

public map[str, real] calculateExactPercentages(map[str, int] riskCounts) {
    int total = totalRiskUnits(riskCounts);
    return (r : (total == 0 ? 0.0 : riskCounts[r] * 100.0 / total) | r <- riskCounts);
}

public map[str, int] resetCounts() {
    return (
        "low"      : 0,
        "moderate" : 0,
        "high"     : 0,
        "veryHigh" : 0
    );
}

public str maintainabilitySymbol(int score) {
    return (score == 2)  ? "++" :
           (score == 1)  ? "+"  :
           (score == 0)  ? "o"  :
           (score == -1) ? "-"  :
           "--";
}
