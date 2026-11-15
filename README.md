## 1. Project Setup

1. Open the **`series---1`** folder directly as the workspace root in VS Code (so `META-INF/RASCAL.MF` is at the root).
2. Place the Java project folders you want to analyze in the root of `series---1/`:
3. Open a Rascal terminal in VS Code:

## 2. Running the Maintainability Report

In the Rascal terminal, import `metrics::Main` and call `analyzeProject("<folder-name>")`:

```rascal
import metrics::Main;

analyzeProject("tiny-project");
analyzeProject("smallsql0.21_src");
analyzeProject("commons-io-2.15.1");
analyzeProject("joda-time-2.12.7");
analyzeProject("hsqldb-2.3.1");
```rascal
main();
```
## 3. Running the Performance Benchmark

To benchmark the runtime across all 5 projects (`tiny-project`, `smallsql0.21_src`, `commons-io-2.15.1`, `joda-time-2.12.7`, and `hsqldb-2.3.1`), import `metrics::Benchmark` and run `runBenchmark()`:

```rascal
import metrics::Benchmark;

runBenchmark();
runBenchmark(runs = 5);
runBenchmark(projects = ["tiny-project", "smallsql0.21_src"], runs = 3);
```

---

## 4. Running Unit Tests

To run the automated unit tests in `src/main/rascal/metrics/Tests.rsc`:

```rascal
import metrics::Tests;
:test
```
