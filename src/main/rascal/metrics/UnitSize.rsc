module metrics::UnitSize

import metrics::Utilities;

import IO;
import List;
import Set;
import String;
import Map;

import lang::java::m3::Core;
import lang::java::m3::AST;

private map[str, int] riskCountsUS = resetCounts();
// Lines of code per risk category: the SIG risk profile is LOC-weighted (Heitlager et al. 2007, Sec. V-C).
private map[str, int] riskLocUS    = resetCounts();

public str riskProfileUnitSize(int locs) {
    if (locs <= 20)  return "low";
    if (locs <= 50)  return "moderate";
    if (locs <= 100) return "high";
    return "veryHigh";
}

public int getUnitSizeRank() {
    map[str, real] percentages = calculateExactPercentages(riskLocUS);
    return calculateProjectRiskRank(
        percentages["moderate"],
        percentages["high"],
        percentages["veryHigh"]
    );
}

// Percentage of unit LOC in each risk category (rounded, for printing only).
public map[str, int] getUnitSizeRiskProfile() {
    return calculatePercentages(riskLocUS);
}

public map[str, int] getUnitSizeMetrics() {
    return riskCountsUS;
}

public int getUnitLOC(Statement impl) {
    return classifyLines(readFileLines(impl.src)).code;
}

// top-down-break: methods of anonymous/local classes are part of the enclosing unit (their lines
// already count there), so they are not counted again as separate units.
public void calculateUnitSizes(list[Declaration] asts) {
    riskCountsUS = resetCounts();
    riskLocUS    = resetCounts();

    top-down-break visit(asts) {
        case \method(_, _, _, _, _, _, Statement impl): {
            int lines = getUnitLOC(impl);
            str risk = riskProfileUnitSize(lines);
            riskCountsUS[risk] += 1;
            riskLocUS[risk] += lines;
        }
        case \constructor(_, _, _, _, Statement impl): {
            int lines = getUnitLOC(impl);
            str risk = riskProfileUnitSize(lines);
            riskCountsUS[risk] += 1;
            riskLocUS[risk] += lines;
        }
    }
}
