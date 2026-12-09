import java.lang.management.ManagementFactory;
import java.util.concurrent.ForkJoinPool;

public class Info {
    public static void main(String[] args) {
        Runtime rt = Runtime.getRuntime();
        long mib = 1024 * 1024;
        System.out.println("java.version=" + System.getProperty("java.version"));
        System.out.println("availableProcessors=" + rt.availableProcessors());
        System.out.println("maxMemory(MiB)=" + rt.maxMemory() / mib);
        System.out.println("totalMemory(MiB)=" + rt.totalMemory() / mib);
        System.out.println("commonPool.parallelism=" + ForkJoinPool.commonPool().getParallelism());
        ManagementFactory.getGarbageCollectorMXBeans()
            .forEach(gc -> System.out.println("gc=" + gc.getName()));
    }
}
