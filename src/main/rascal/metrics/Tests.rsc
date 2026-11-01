module metrics::Tests

import metrics::Utilities;
import metrics::Volume;
import metrics::UnitSize;
import metrics::UnitComplexity;
import metrics::Duplicate;
import metrics::UnitInterfacing;
import metrics::Main;

import List;
import Map;
import IO;
import lang::java::m3::AST;

// 1. Test comment & blank line classification
test bool testClassifyLinesHandlesCommentsAndStrings() {
    list[str] sample = [
        "package demo;",
        "",
        "// Single line comment",
        "/* Multi-line",
        "   block comment */",
        "public class Foo { /* inline comment */",
        "    String s = \"// not a comment /* neither */\";",
        "    int x = 1; // trailing comment",
        "}"
    ];
    tuple[list[str] codeLines, int code, int comment, int blank, int total] res = classifyLines(sample);
    return res.code == 5 && res.comment == 3 && res.blank == 1 && res.total == 9;
}

// 2. Test Volume SIG Rank thresholds
test bool testVolumeRankThresholds() {
    return calculateVolumeRank(24000)   == 2
        && calculateVolumeRank(66000)   == 2
        && calculateVolumeRank(66001)   == 1
        && calculateVolumeRank(168000)  == 1
        && calculateVolumeRank(300000)  == 0
        && calculateVolumeRank(800000)  == -1
        && calculateVolumeRank(1500000) == -2;
}

// 3. Test Unit Size & Complexity Risk Profile Rank thresholds
test bool testProjectRiskRankThresholds() {
    return calculateProjectRiskRank(20, 0, 0)  == 2   // ++
        && calculateProjectRiskRank(28, 4, 0)  == 1   // +
        && calculateProjectRiskRank(35, 8, 0)  == 0   // o
        && calculateProjectRiskRank(45, 12, 3) == -1  // -
        && calculateProjectRiskRank(20, 0, 6)  == -2; // --
}

// 4. Test Cyclomatic Complexity on synthetic AST statements
test bool testCyclomaticComplexityCalculation() {
    Expression cond = \number("1");
    Statement emptyStmt = \empty();
    // Base method with an if-else and a while loop -> CC = 1 + 1 + 1 = 3
    Statement body = \block([
        \if(cond, emptyStmt, emptyStmt),
        \while(cond, emptyStmt)
    ]);
    return getComplexity(body) == 3;
}

// 5. Test Duplication detection (including overlapping 7-line clone)
test bool testDuplicationDetectionAndOverlap() {
    list[str] block7 = ["a=1;", "b=2;", "c=3;", "d=4;", "e=5;", "f=6;", "g=7;"];
    list[str] unique3 = ["x=1;", "y=2;", "z=3;"];
    // File 1 has 7 lines (block7) + 3 unique lines = 10 lines
    // File 2 has the exact same 7 lines (block7) = 7 lines
    // Total duplicated lines across both files should be 7 + 7 = 14 lines
    int dupLines = calculateDuplicationFromLines([block7 + unique3, block7]);
    return dupLines == 14;
}

// 6. Test Duplication SIG Rank thresholds
test bool testDuplicationRankThresholds() {
    return calculateDuplicationRank(2.5)  == 2
        && calculateDuplicationRank(4.5)  == 1
        && calculateDuplicationRank(7.0)  == 0
        && calculateDuplicationRank(15.0) == -1
        && calculateDuplicationRank(25.0) == -2;
}

// 7. Test Maintainability aggregation
test bool testMaintainabilityAggregation() {
    // Volume: ++ (2), Duplication: + (1), UnitSize: + (1), UnitComplexity: + (1)
    // Analysability = round((2+1+1)/3.0) = 1 (+)
    // Changeability = round((1+1)/2.0)   = 1 (+)
    // Testability   = round((1+1)/2.0)   = 1 (+)
    // Overall       = round((1+1+1)/3.0) = 1 (+)
    map[str, int] res = computeMaintainability(2, 1, 1, 1);
    return res["analysability"] == 1
        && res["changeability"] == 1
        && res["testability"]   == 1
        && res["overall"]       == 1;
}

public int main(list[str] args = []) {
    println("Running verification unit tests...");
    bool t1 = testClassifyLinesHandlesCommentsAndStrings();
    bool t2 = testVolumeRankThresholds();
    bool t3 = testProjectRiskRankThresholds();
    bool t4 = testCyclomaticComplexityCalculation();
    bool t5 = testDuplicationDetectionAndOverlap();
    bool t6 = testDuplicationRankThresholds();
    bool t7 = testMaintainabilityAggregation();
    println("1. classifyLines (comments/strings/blank) : <t1 ? "PASS" : "FAIL">");
    println("2. Volume SIG Rank Thresholds             : <t2 ? "PASS" : "FAIL">");
    println("3. Project Risk Profile Rank Thresholds   : <t3 ? "PASS" : "FAIL">");
    println("4. Cyclomatic Complexity AST Calculation  : <t4 ? "PASS" : "FAIL">");
    println("5. Duplication Detection & Overlap Merge  : <t5 ? "PASS" : "FAIL">");
    println("6. Duplication SIG Rank Thresholds        : <t6 ? "PASS" : "FAIL">");
    println("7. Maintainability Score Aggregation      : <t7 ? "PASS" : "FAIL">");
    bool allPassed = t1 && t2 && t3 && t4 && t5 && t6 && t7;
    println("Overall Test Status: <allPassed ? "ALL 7 TESTS PASSED" : "SOME TESTS FAILED">");
    return allPassed ? 0 : 1;
}

