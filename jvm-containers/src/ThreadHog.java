import java.util.concurrent.CountDownLatch;

// Starts parked platform threads; each recurses first so its stack pages get committed (no heap garbage).
public class ThreadHog {
    static long depth(int n, long a, long b, long c, long d) {
        if (n == 0) return a + b + c + d;
        long e = a + 1, f = b + 2, g = c + 3, h = d + 4;
        return depth(n - 1, e, f, g, h) + e;
    }
    public static void main(String[] args) throws Exception {
        CountDownLatch never = new CountDownLatch(1);
        int recurse = Integer.parseInt(args.length > 0 ? args[0] : "5000");
        for (int i = 1; ; i++) {
            Thread t = new Thread(() -> { depth(recurse, 1, 2, 3, 4); try { never.await(); } catch (InterruptedException e) { } });
            t.setDaemon(true);
            t.start();
            if (i % 100 == 0) System.out.println("threads=" + i);
        }
    }
}
