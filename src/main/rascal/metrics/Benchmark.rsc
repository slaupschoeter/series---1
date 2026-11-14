module metrics::Benchmark

import metrics::Utilities;
import metrics::Volume;
import metrics::UnitSize;
import metrics::UnitComplexity;
import metrics::Duplicate;
import metrics::UnitInterfacing;
import metrics::Main;

import IO;
import List;
import Map;
import String;
import util::Math;
import util::Benchmark;
import lang::java::m3::AST;

// Default suite of 5 projects ordered from smallest to largest LOC:
// 1. tiny-project      (hand-verifiable synthetic project)
// 2. smallsql0.21_src  (provided small project)
// 3. commons-io-2.15.1 (Apache Commons IO 2.15.1 - https://github.com/apache/commons-io/tree/rel/commons-io-2.15.1)
// 4. joda-time-2.12.7  (Joda-Time 2.12.7 - https://github.com/JodaOrg/joda-time/tree/v2.12.7)
// 5. hsqldb-2.3.1      (provided large project)
public list[str] defaultBenchmarkProjects = [
    "tiny-project",
    "smallsql0.21_src",
    "commons-io-2.15.1",
    "joda-time-2.12.7",
    "hsqldb-2.3.1"
];

public alias BenchmarkResult = tuple[
    str project,
    int files,
    int locCode,
    int units,
    int loadMs,
    int volMs,
    int usMs,
    int ccMs,
    int dupMs,
    int uiMs,
    int totalMs,
    str overallRank
];

public BenchmarkResult benchmarkProject(str folderName, int runs = 1) {
    loc projectLocation = findProject(folderName);
    int actualRuns = runs < 1 ? 1 : runs;

    int sumLoad  = 0;
    int sumVol   = 0;
    int sumUS    = 0;
    int sumCC    = 0;
    int sumDup   = 0;
    int sumUI    = 0;
    int sumTotal = 0;

    int numFiles = 0;
    int codeLines = 0;
    int numUnits = 0;
    str finalRank = "o";

    for (int r <- [0 .. actualRuns]) {
        int tStart = realTime();

        // Phase 0: Load files & ASTs
        int t0 = realTime();
        tuple[list[loc] files, list[Declaration] asts] projectData = loadProjectData(projectLocation);
        list[loc] javaFiles = projectData.files;
        list[Declaration] asts = projectData.asts;
        sumLoad += (realTime() - t0);
        numFiles = size(javaFiles);

        // Phase 1: Volume
        int t1 = realTime();
        map[str, int] volResults = computeVolume(javaFiles);
        codeLines = volResults["code"];
        int vRank = calculateVolumeRank(codeLines);
        sumVol += (realTime() - t1);

        // Phase 2: Unit Size
        int t2 = realTime();
        calculateUnitSizes(asts);
        int usRank = getUnitSizeRank();
        numUnits = totalRiskUnits(getUnitSizeMetrics());
        sumUS += (realTime() - t2);

        // Phase 3: Unit Complexity
        int t3 = realTime();
        calculateCC(asts);
        int ccRank = getUnitComplexityRank();
        sumCC += (realTime() - t3);

        // Phase 4: Duplication
        int t4 = realTime();
        calculateDuplication(javaFiles);
        int dRank = computeRank(consideredLines);
        sumDup += (realTime() - t4);

        // Phase 5: Unit Interfacing
        int t5 = realTime();
        calculateUI(asts);
        int uiRank = getUnitInterfaceRank();
        sumUI += (realTime() - t5);

        // Phase 6: Aggregation
        map[str, int] maint = computeMaintainability(vRank, dRank, usRank, ccRank);
        finalRank = maintainabilitySymbol(maint["overall"]);

        sumTotal += (realTime() - tStart);
    }

    return <
        folderName,
        numFiles,
        codeLines,
        numUnits,
        round(toReal(sumLoad)  / actualRuns),
        round(toReal(sumVol)   / actualRuns),
        round(toReal(sumUS)    / actualRuns),
        round(toReal(sumCC)    / actualRuns),
        round(toReal(sumDup)   / actualRuns),
        round(toReal(sumUI)    / actualRuns),
        round(toReal(sumTotal) / actualRuns),
        finalRank
    >;
}

public void runBenchmark(list[str] projects = defaultBenchmarkProjects, int runs = 1) {
    println("==========================================================================================================");
    println("Starting Runtime Performance Benchmark (runs per project = <runs>)");
    println("==========================================================================================================\n");

    list[BenchmarkResult] results = [];
    for (str proj <- projects) {
        println("Benchmarking <proj>...");
        BenchmarkResult res;
        try {
            res = benchmarkProject(proj, runs = runs);
        } catch str missing: {
            println("  - Skipped: <missing>\n");
            continue;
        }
        results += [res];
        println("  - Done: <res.files> files, <res.locCode> LOC, <res.units> units in <res.totalMs> ms (Overall Rank: <res.overallRank>)\n");
    }

    println("==========================================================================================================");
    println("PERFORMANCE BENCHMARK RESULTS TABLE (Times in ms, averaged over <runs> run(s))");
    println("==========================================================================================================");
    println("Project               | Files |    LOC | Units | Load(ms) | Vol(ms) |  US(ms) |  CC(ms) | Dup(ms) |  UI(ms) | Total(ms) | Rank");
    println("----------------------+-------+--------+-------+----------+---------+---------+---------+---------+---------+-----------+-----");
    for (BenchmarkResult r <- results) {
        println("<left(r.project, 21)> | <right("<r.files>", 5)> | <right("<r.locCode>", 6)> | <right("<r.units>", 5)> | <right("<r.loadMs>", 8)> | <right("<r.volMs>", 7)> | <right("<r.usMs>", 7)> | <right("<r.ccMs>", 7)> | <right("<r.dupMs>", 7)> | <right("<r.uiMs>", 7)> | <right("<r.totalMs>", 9)> |   <left(r.overallRank, 2)>");
    }
    println("==========================================================================================================\n");

    println("--- CSV Output (for plotting in Python / Excel / LaTeX) ---");
    println("project,files,loc,units,load_ms,volume_ms,unit_size_ms,complexity_ms,duplication_ms,interfacing_ms,total_ms,overall_rank");
    for (BenchmarkResult r <- results) {
        println("<r.project>,<r.files>,<r.locCode>,<r.units>,<r.loadMs>,<r.volMs>,<r.usMs>,<r.ccMs>,<r.dupMs>,<r.uiMs>,<r.totalMs>,<r.overallRank>");
    }
}

public int main(int runs = 1) {
    runBenchmark(runs = runs);
    return 0;
}
