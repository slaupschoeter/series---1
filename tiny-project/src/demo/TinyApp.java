package demo;

// Single-line comment (1 comment line)
/* Multi-line block comment
   spanning two lines (2 comment lines) */
public class TinyApp {

    // Method A: 2 parameters, 3 decision points (if, &&, for) -> CC = 4
    public int methodA(int a, int b) {
        int sum = 0;
        int step = 1;
        int limit = 10;
        sum = sum + step;
        step = step + 1;
        limit = limit - 1;
        if (a > 0 && b > 0) {
            for (int i = 0; i < limit; i++) {
                sum += i;
            }
        }
        return sum;
    }

    // Method B: 3 parameters, 1 decision point (while) -> CC = 2
    public int methodB(int x, int y, int z) {
        int sum = 0;
        int step = 1;
        int limit = 10;
        sum = sum + step;
        step = step + 1;
        limit = limit - 1;
        while (x < limit) {
            x += step;
        }
        return sum + y + z;
    }
}