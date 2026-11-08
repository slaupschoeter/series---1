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
