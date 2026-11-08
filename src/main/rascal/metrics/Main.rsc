module metrics::Main

import metrics::Utilities;
import metrics::Volume;
import metrics::UnitSize;
import metrics::UnitComplexity;
import metrics::Duplicate;
import metrics::UnitInterfacing;

import IO;
import List;
import Map;
import String;
import util::Math;
import util::Benchmark;

import lang::java::m3::Core;
import lang::java::m3::AST;

public loc smallsqlLocation = |cwd:///smallsql0.21_src|;
public loc hsqlLocation     = |cwd:///hsqldb-2.3.1|;

// Compute SIG Maintainability sub-characteristics (ISO/IEC 9126 mapping):
// - Analysability:  Volume, Duplication, Unit Size
// - Changeability:  Unit Complexity, Duplication
// - Testability:    Unit Complexity, Unit Size
// - Maintainability: Average of Analysability, Changeability, and Testability
public map[str, int] computeMaintainability(int volRank, int dupRank, int unitSizeRank, int unitCompRank) {
    int analysability = round(toReal(volRank + dupRank + unitSizeRank) / 3.0);
    int changeability = round(toReal(unitCompRank + dupRank) / 2.0);
    int testability   = round(toReal(unitCompRank + unitSizeRank) / 2.0);
    int overall       = round(toReal(analysability + changeability + testability) / 3.0);

    return (
        "analysability" : analysability,
        "changeability" : changeability,
        "testability"   : testability,
        "overall"       : overall
    );
}

public void analyzeProject(loc projectLocation, str projectName) {
    int startTime = realTime();
    println("============================================================");
    println("Analyzing Project: <projectName> (<projectLocation>)");
    println("============================================================");

    tuple[list[loc] files, list[Declaration] asts] projectData = loadProjectData(projectLocation);
    list[loc] javaFiles = projectData.files;
    list[Declaration] asts = projectData.asts;
    println("Loaded <size(javaFiles)> Java compilation units.");

    // 1. Volume
    println("\n--- 1. Volume ---");
    map[str, int] volResults = computeVolume(javaFiles);
    int totalCodeLines = volResults["code"];
    volumeRank = calculateVolumeRank(totalCodeLines);
    println("Lines of Code (LOC) : <totalCodeLines> (Comments: <volResults["comment"]>, Blank: <volResults["blank"]>, Total: <volResults["total"]>)");
    println("Volume Rank         : <maintainabilitySymbol(volumeRank)>");

    // 2. Unit Size
    println("\n--- 2. Unit Size ---");
    calculateUnitSizes(asts);
    map[str, int] usMetrics = getUnitSizeMetrics();
    map[str, int] usProfile = getUnitSizeLocRiskProfile();
    int usRank = getUnitSizeRank();
    int totalUnits = totalRiskUnits(usMetrics);
    println("Total Concrete Units: <totalUnits>");
    println("Unit Size Counts    : low: <usMetrics["low"]>, moderate: <usMetrics["moderate"]>, high: <usMetrics["high"]>, very high: <usMetrics["veryHigh"]>");
    println("Unit Size Profile   : low: <usProfile["low"]>%, moderate: <usProfile["moderate"]>%, high: <usProfile["high"]>%, very high: <usProfile["veryHigh"]>%");
    println("Unit Size Rank      : <maintainabilitySymbol(usRank)>");

    // 3. Unit Complexity
    println("\n--- 3. Unit Complexity ---");
    calculateCC(asts);
    map[str, int] ccMetrics = getUnitComplexityMetrics();
    map[str, int] ccProfile = getUnitComplexityRiskProfile();
    int ccRank = getUnitComplexityRank();
    println("Complexity Counts   : low: <ccMetrics["low"]>, moderate: <ccMetrics["moderate"]>, high: <ccMetrics["high"]>, very high: <ccMetrics["veryHigh"]>");
    println("Complexity Profile  : low: <ccProfile["low"]>%, moderate: <ccProfile["moderate"]>%, high: <ccProfile["high"]>%, very high: <ccProfile["veryHigh"]>%");
    println("Unit Complexity Rank: <maintainabilitySymbol(ccRank)>");

    // 4. Duplication
    println("\n--- 4. Duplication ---");
    int dupLines = calculateDuplication(javaFiles);
    duplicationRank = computeRank(consideredLines);
    println("Duplicated Lines    : <dupLines> / <consideredLines> LOC");
    println("Duplication Percent : <round(duplicationPercent * 100.0) / 100.0>%");
    println("Duplication Rank    : <maintainabilitySymbol(duplicationRank)>");

    // 5. Bonus Metric: Unit Interfacing
    println("\n--- 5. Unit Interfacing (Bonus Metric) ---");
    calculateUI(asts);
    map[str, int] uiMetrics = getUnitInterfaceMetrics();
    map[str, int] uiProfile = getUnitInterfaceRiskProfile();
    int uiRank = getUnitInterfaceRank();
    println("Interfacing Counts  : low: <uiMetrics["low"]>, moderate: <uiMetrics["moderate"]>, high: <uiMetrics["high"]>, very high: <uiMetrics["veryHigh"]>");
    println("Interfacing Profile : low: <uiProfile["low"]>%, moderate: <uiProfile["moderate"]>%, high: <uiProfile["high"]>%, very high: <uiProfile["veryHigh"]>%");
    println("Unit Interface Rank : <maintainabilitySymbol(uiRank)>");

    // 6. Maintainability Aggregation
    map[str, int] maint = computeMaintainability(volumeRank, duplicationRank, usRank, ccRank);
    int elapsedMs = realTime() - startTime;

    println("\n--- SIG Maintainability Ratings (<projectName>) ---");
    println("Analysability          : <maintainabilitySymbol(maint["analysability"])>");
    println("Changeability          : <maintainabilitySymbol(maint["changeability"])>");
    println("Testability            : <maintainabilitySymbol(maint["testability"])>");
    println("Overall Maintainability: <maintainabilitySymbol(maint["overall"])>");
    println("Analysis Time          : <elapsedMs> ms");
    println("============================================================\n");
}

public void runSmallSQL() {
    analyzeProject(smallsqlLocation, "SmallSQL (0.21)");
}

public void runHSQLDB() {
    analyzeProject(hsqlLocation, "HSQLDB (2.3.1)");
}

public int main(list[str] args = []) {
    println("Starting SIG Maintainability Model Analysis...\n");
    if ("smallsql" in args) {
        runSmallSQL();
    } else if ("hsqldb" in args) {
        runHSQLDB();
    } else {
        runSmallSQL();
        runHSQLDB();
    }
    println("Completed SIG Maintainability Model Analysis.");
    return 0;
}
