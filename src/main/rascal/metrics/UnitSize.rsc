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

public map[str, int] getUnitSizeRiskProfile() {
    return calculatePercentages(riskCountsUS);
}

public map[str, int] getUnitSizeLocRiskProfile() {
    return calculatePercentages(riskLocUS);
}

public map[str, int] getUnitSizeMetrics() {
    return riskCountsUS;
}

public int getUnitLOC(Statement impl) {
    return classifyLines(readFileLines(impl.src)).code;
}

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
