import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ForkJoinPool;
import java.util.stream.IntStream;

public class CfTest {
    public static void main(String[] args) throws Exception {
        System.out.println("java.version=" + System.getProperty("java.version")
            + " availableProcessors=" + Runtime.getRuntime().availableProcessors()
            + " commonPool.parallelism=" + ForkJoinPool.commonPool().getParallelism());
        System.out.println("supplyAsync thread=" + CompletableFuture.supplyAsync(() -> Thread.currentThread().getName()).get());
        // Four tasks that each block for one second, no executor given.
        long t0 = System.nanoTime();
        CompletableFuture<?>[] fs = IntStream.range(0, 4).mapToObj(i -> CompletableFuture.runAsync(() -> {
            try { Thread.sleep(1000); } catch (InterruptedException e) { throw new RuntimeException(e); }
        })).toArray(CompletableFuture[]::new);
        CompletableFuture.allOf(fs).get();
        System.out.println("4 blocking 1s tasks took ms=" + (System.nanoTime() - t0) / 1_000_000);
    }
}
