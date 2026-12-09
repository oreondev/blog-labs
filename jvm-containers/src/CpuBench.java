import java.util.stream.LongStream;

// CPU-bound parallel stream: count primes below N, 5 timed runs after 2 warm-ups.
public class CpuBench {
    static boolean isPrime(long n) {
        if (n < 2) return false;
        for (long d = 2; d * d <= n; d++) if (n % d == 0) return false;
        return true;
    }
    public static void main(String[] args) {
        long n = args.length > 0 ? Long.parseLong(args[0]) : 5_000_000L;
        System.out.println("availableProcessors=" + Runtime.getRuntime().availableProcessors()
            + " commonPool.parallelism=" + java.util.concurrent.ForkJoinPool.commonPool().getParallelism());
        for (int run = -2; run < 5; run++) {
            long t0 = System.nanoTime();
            long c = LongStream.range(0, n).parallel().filter(CpuBench::isPrime).count();
            long ms = (System.nanoTime() - t0) / 1_000_000;
            if (run >= 0) System.out.println("run " + run + ": primes=" + c + " time_ms=" + ms);
        }
    }
}
