This file is a merged representation of the entire codebase, combined into a single document by Repomix.

# File Summary

## Purpose
This file contains a packed representation of the entire repository's contents.
It is designed to be easily consumable by AI systems for analysis, code review,
or other automated processes.

## File Format
The content is organized as follows:
1. This summary section
2. Repository information
3. Directory structure
4. Repository files (if enabled)
5. Multiple file entries, each consisting of:
  a. A header with the file path (## File: path/to/file)
  b. The full contents of the file in a code block

## Usage Guidelines
- This file should be treated as read-only. Any changes should be made to the
  original repository files, not this packed version.
- When processing this file, use the file path to distinguish
  between different files in the repository.
- Be aware that this file may contain sensitive information. Handle it with
  the same level of security as you would the original repository.

## Notes
- Some files may have been excluded based on .gitignore rules and Repomix's configuration
- Binary files are not included in this packed representation. Please refer to the Repository Structure section for a complete list of file paths, including binary files
- Files matching patterns in .gitignore are excluded
- Files matching default ignore patterns are excluded
- Files are sorted by Git change count (files with more changes are at the bottom)

# Directory Structure
```
META-INF/
  RASCAL.MF
src/
  main/
    rascal/
      metrics/
        Duplicate.rsc
        Main.rsc
        Tests.rsc
        UnitComplexity.rsc
        UnitInterfacing.rsc
        UnitSize.rsc
        Utilities.rsc
        Volume.rsc
      series0/
        Warmup.rsc
pom.xml
```

# Files

## File: META-INF/RASCAL.MF
```
Manifest-Version: 0.0.1
Project-Name: series---1
Source: src/main/rascal
Require-Libraries:
```

## File: src/main/rascal/metrics/Tests.rsc
```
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
```

## File: src/main/rascal/metrics/Volume.rsc
```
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

// SIG Java Volume thresholds (in KLOC: 0-66 -> ++, 66-246 -> +, 246-665 -> o, 665-1310 -> -, >1310 -> --)
public int calculateVolumeRank(int linesOfCode) {
    if (linesOfCode <= 66000)   return 2;
    if (linesOfCode <= 246000)  return 1;
    if (linesOfCode <= 665000)  return 0;
    if (linesOfCode <= 1310000) return -1;
    return -2;
}
```

## File: pom.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <groupId>org.rascalmpl</groupId>
  <artifactId>series---1</artifactId>
  <version>0.1.0-SNAPSHOT</version>

  <properties>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>

  <repositories>
    <repository>
        <id>usethesource</id>
        <url>https://releases.usethesource.io/maven/</url>
    </repository>
  </repositories>

  <pluginRepositories>
    <pluginRepository>
       <id>usethesource</id>
       <url>https://releases.usethesource.io/maven/</url>
    </pluginRepository>
  </pluginRepositories>

  <dependencies>
    <dependency>
      <groupId>org.rascalmpl</groupId>
      <artifactId>rascal</artifactId>
      <version>0.40.17</version>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>3.8.0</version>
        <configuration>
          <compilerArgument>-parameters</compilerArgument> 
          <release>11</release>
        </configuration>
      </plugin>
      <plugin>
        <groupId>org.rascalmpl</groupId>
        <artifactId>rascal-maven-plugin</artifactId>
        <version>0.8.2</version>
        <configuration>
          <errorsAsWarnings>true</errorsAsWarnings>
          <bin>${project.build.outputDirectory}</bin>
          <srcs>
            <src>${project.basedir}/src/main/rascal</src>
          </srcs>
        </configuration>
      </plugin>
    </plugins>
  </build>
</project>
```

## File: src/main/rascal/metrics/Duplicate.rsc
```
module metrics::Duplicate

import metrics::Utilities;
import metrics::Volume;

import IO;
import String;
import List;
import Set;
import Map;
import util::Math;

public int duplicationRank = 0;
public real duplicationPercent = 0.0;
public int redundantLines = 0;
public int consideredLines = 0;

private int BLOCK_SIZE = 6;

private bool skipHeaderLine(str cleanLine) =
       startsWith(cleanLine, "import ")
    || startsWith(cleanLine, "package ");

// Compute duplicated lines across a list of clean code line sequences (one list[str] per file).
// A line (fileIdx, lineIdx) is counted as duplicated if it belongs to at least one contiguous
// block of 6 clean code lines that occurs more than once across the codebase.
public int calculateDuplicationFromLines(list[list[str]] fileLinesList) {
    consideredLines = 0;
    if (isEmpty(fileLinesList)) {
        redundantLines = 0;
        return 0;
    }

    // Map each 6-line block signature (joined by newline) to the list of <fileIdx, startLineIdx> occurrences
    map[str, list[tuple[int fileIdx, int startIdx]]] blockOccurrences = ();

    for (int fIdx <- [0 .. size(fileLinesList)]) {
        list[str] filteredLines = [line | str line <- fileLinesList[fIdx], !skipHeaderLine(line)];
        int numLines = size(filteredLines);
        consideredLines += numLines;

        int startIdx = 0;
        while (startIdx + BLOCK_SIZE <= numLines) {
            str blockKey = intercalate("\n", slice(filteredLines, startIdx, BLOCK_SIZE));
            if (blockKey in blockOccurrences) {
                blockOccurrences[blockKey] += [<fIdx, startIdx>];
            } else {
                blockOccurrences[blockKey] = [<fIdx, startIdx>];
            }
            startIdx += 1;
        }
    }

    // Collect every unique (fileIdx, lineIdx) coordinate that is part of a duplicated 6-line block.
    // Using a set automatically merges overlapping 6-line blocks without double-counting lines.
    set[tuple[int fileIdx, int lineIdx]] duplicatedLineCoords = {
        <occ.fileIdx, occ.startIdx + offset>
        | str blk <- domain(blockOccurrences),
          size(blockOccurrences[blk]) > 1,
          tuple[int fileIdx, int startIdx] occ <- blockOccurrences[blk],
          int offset <- [0 .. BLOCK_SIZE]
    };

    redundantLines = size(duplicatedLineCoords);
    return redundantLines;
}

public int calculateDuplication(list[loc] javaFiles) {
    list[list[str]] allFileCodeLines = [extractCleanCodeLines(f) | loc f <- javaFiles];
    return calculateDuplicationFromLines(allFileCodeLines);
}

// SIG Duplication thresholds: 0-3% -> ++, 3-5% -> +, 5-10% -> o, 10-20% -> -, >20% -> --
public int calculateDuplicationRank(real dupPct) {
    if (dupPct <= 3.0)  return 2;
    if (dupPct <= 5.0)  return 1;
    if (dupPct <= 10.0) return 0;
    if (dupPct <= 20.0) return -1;
    return -2;
}

public int computeRank(int totalCodeLines) {
    if (totalCodeLines <= 0) {
        duplicationPercent = 0.0;
        duplicationRank = 2;
        return duplicationRank;
    }

    duplicationPercent = (redundantLines * 100.0) / totalCodeLines;
    duplicationRank = calculateDuplicationRank(duplicationPercent);
    return duplicationRank;
}
```

## File: src/main/rascal/metrics/Main.rsc
```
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
```

## File: src/main/rascal/metrics/UnitComplexity.rsc
```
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
```

## File: src/main/rascal/metrics/UnitInterfacing.rsc
```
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
```

## File: src/main/rascal/metrics/UnitSize.rsc
```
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
```

## File: src/main/rascal/metrics/Utilities.rsc
```
module metrics::Utilities

import IO;
import List;
import Set;
import String;
import Map;
import util::Math;

import lang::java::m3::Core;
import lang::java::m3::AST;

// Load both M3 file locations and ASTs in a single pass to avoid parsing the project twice
public tuple[list[loc] files, list[Declaration] asts] loadProjectData(loc projectLocation) {
    M3 model = createM3FromMavenProject(projectLocation);
    list[loc] javaFiles = sort([f | f <- files(model.containment), isCompilationUnit(f)]);
    list[Declaration] asts = [createAstFromFile(f, true) | f <- javaFiles];
    return <javaFiles, asts>;
}

public list[Declaration] getASTs(loc projectLocation) {
    M3 model = createM3FromMavenProject(projectLocation);
    return [createAstFromFile(f, true)
            | f <- files(model.containment), isCompilationUnit(f)];
}

public list[loc] getJavaFiles(loc projectLocation) {
    M3 model = createM3FromMavenProject(projectLocation);
    return sort([f | f <- files(model.containment), isCompilationUnit(f)]);
}

// Number of double quotes, not counting escaped quotes (\") or the character literal '"'.
private int countQuotes(str s) =
    size(findAll(replaceAll(replaceAll(replaceAll(s, "\\\\", ""), "\\\"", ""), "\'\"\'", ""), "\""));

// Strip comments from a sequence of lines and classify each line into code, comment, or blank.
// Correctly handles multi-line block comments (/* ... */), inline block comments, and single-line comments (//).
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

        // Handle inline or multi-line /* ... */ comments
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

        // Strip trailing // comment if not inside a string literal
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

// SIG Risk Threshold evaluation (used by Unit Size, Unit Complexity, and Unit Interfacing)
// Score scale: 2 ("++"), 1 ("+"), 0 ("o"), -1 ("-"), -2 ("--")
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

// Unrounded percentages for ranking: rounding first would turn 0.4% very high code into 0%.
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
```

## File: src/main/rascal/series0/Warmup.rsc
```
module series0::Warmup

import lang::java::m3::AST;
import lang::java::m3::Core;
import IO;
import List;
import Map;
import Set;
import String;

public list[Declaration] getASTs(loc projectLocation) {
    M3 model = createM3FromMavenProject(projectLocation);
    return [createAstFromFile(f, true)
            | f <- files(model.containment), isCompilationUnit(f)];
}

public int getNumberOfInterfaces(list[Declaration] asts) {
    int interfaces = 0;
    visit(asts) {
        case \interface(_, _, _, _, _, _): interfaces += 1;
    }
    return interfaces;
}

public int getNumberOfForLoops(list[Declaration] asts) {
    int forLoops = 0;
    visit(asts) {
        case \for(_, _, _):       forLoops += 1;
        case \for(_, _, _, _):    forLoops += 1;
        case \foreach(_, _, _):   forLoops += 1;
    }
    return forLoops;
}

public tuple[int freq, list[str] names] mostOccurringVariables(list[Declaration] asts) {
    map[str, int] counts = ();
    // A variable's name is an \id(str) expression, not a plain string.
    visit(asts) {
        case \variable(\id(str name), _):       counts[name] ? 0 += 1;
        case \variable(\id(str name), _, _):    counts[name] ? 0 += 1;
    }
    int maxFreq = counts == () ? 0 : max(range(counts));
    return <maxFreq, sort([k | str k <- counts, counts[k] == maxFreq])>;
}

public tuple[int freq, list[str] numbers] mostOccurringNumber(list[Declaration] asts) {
    map[str, int] counts = ();
    visit(asts) {
        case \number(str numVal): counts[numVal] ? 0 += 1;
    }
    int maxFreq = counts == () ? 0 : max(range(counts));
    return <maxFreq, sort([k | str k <- counts, counts[k] == maxFreq])>;
}

public list[loc] findNullReturned(list[Declaration] asts) {
    list[loc] locations = [];
    visit(asts) {
        case Statement s: \return(\null()): locations += [s.src];
    }
    return locations;
}
```
