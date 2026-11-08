module metrics::UnitInterfacing

import metrics::Utilities;

import IO;
import List;
import Set;
import String;
import Map;

import lang::java::m3::Core;
import lang::java::m3::AST;

private map[str, int] riskCountsUI = resetCounts();

// SIG Unit Interfacing thresholds (number of parameters per unit):
// <= 2: low, 3-4: moderate, 5-6: high, >= 7: veryHigh
public str riskProfileUI(int params) {
    if (params <= 2) return "low";
    if (params <= 4) return "moderate";
    if (params <= 6) return "high";
    return "veryHigh";
}

public int getUnitInterfaceRank() {
    map[str, real] percentages = calculateExactPercentages(riskCountsUI);
    return calculateProjectRiskRank(
        percentages["moderate"],
        percentages["high"],
        percentages["veryHigh"]
    );
}

public map[str, int] getUnitInterfaceRiskProfile() {
    return calculatePercentages(riskCountsUI);
}

public map[str, int] getUnitInterfaceMetrics() {
    return riskCountsUI;
}

public void calculateUI(list[Declaration] asts) {
    riskCountsUI = resetCounts();

    visit(asts) {
        case \method(_, _, _, _, list[Declaration] params, _, _): {
            int sizeParams = size(params);
            str risk = riskProfileUI(sizeParams);
            riskCountsUI[risk] += 1;
        }
        case \constructor(_, _, list[Declaration] params, _, _): {
            int sizeParams = size(params);
            str risk = riskProfileUI(sizeParams);
            riskCountsUI[risk] += 1;
        }
    }
}
