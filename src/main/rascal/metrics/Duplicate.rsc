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
