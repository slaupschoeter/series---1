module metrics::UnitComplexity

import metrics::Utilities;
import metrics::UnitSize;

import IO;
import List;
import Set;
import String;
import Map;

import lang::java::m3::Core;
import lang::java::m3::AST;

private map[str, int] riskCountsCC = resetCounts();
// Lines of code per risk category: the SIG risk profile is LOC-weighted (Heitlager et al. 2007, Sec. V-C).
private map[str, int] riskLocCC    = resetCounts();

public str riskProfileCC(int cc) {
    if (cc <= 10) return "low";
    if (cc <= 20) return "moderate";
    if (cc <= 50) return "high";
    return "veryHigh";
}

public int getUnitComplexityRank() {
    map[str, real] percentages = calculateExactPercentages(riskLocCC);
    return calculateProjectRiskRank(
        percentages["moderate"],
        percentages["high"],
        percentages["veryHigh"]
    );
}

// Percentage of unit LOC in each risk category (rounded, for printing only).
public map[str, int] getUnitComplexityRiskProfile() {
    return calculatePercentages(riskLocCC);
}

public map[str, int] getUnitComplexityMetrics() {
    return riskCountsCC;
}

// Compute McCabe's Cyclomatic Complexity of a method/constructor body
public int getComplexity(Statement impl) {
    int cc = 1;

    visit(impl) {
        // Conditional branching
        case \if(_, _)              : cc += 1;
        case \if(_, _, _)           : cc += 1;
        case \case(_)               : cc += 1;
        case \caseRule(_)           : cc += 1;

        // Loops
        case \do(_, _)              : cc += 1;
        case \foreach(_, _, _)      : cc += 1;
        case \for(_, _, _, _)       : cc += 1;
        case \for(_, _, _)          : cc += 1;
        case \while(_, _)           : cc += 1;

        // Exception handling
        case \catch(_, _)           : cc += 1;

        // Short-circuit boolean and ternary operators
        case \conditionalOr(_, _)   : cc += 1;
        case \conditionalAnd(_, _)  : cc += 1;
        case \conditional(_, _, _)  : cc += 1;
    }

    return cc;
}

public void calculateCC(list[Declaration] asts) {
    riskCountsCC = resetCounts();
    riskLocCC    = resetCounts();

    // top-down-break: same unit definition as calculateUnitSizes.
    top-down-break visit(asts) {
        case \method(_, _, _, _, _, _, Statement impl): {
            int cc = getComplexity(impl);
            str risk = riskProfileCC(cc);
            riskCountsCC[risk] += 1;
            riskLocCC[risk] += getUnitLOC(impl);
        }
        case \constructor(_, _, _, _, Statement impl): {
            int cc = getComplexity(impl);
            str risk = riskProfileCC(cc);
            riskCountsCC[risk] += 1;
            riskLocCC[risk] += getUnitLOC(impl);
        }
    }
}
