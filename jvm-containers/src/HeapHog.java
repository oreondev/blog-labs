import java.util.ArrayList;
import java.util.List;

// Allocates 10 MiB byte arrays and keeps them reachable until something gives.
public class HeapHog {
    public static void main(String[] args) throws Exception {
        List<byte[]> keep = new ArrayList<>();
        long mib = 1024 * 1024;
        System.out.println("maxMemory(MiB)=" + Runtime.getRuntime().maxMemory() / mib);
        for (int i = 1; ; i++) {
            byte[] b = new byte[10 * 1024 * 1024];
            for (int j = 0; j < b.length; j += 4096) b[j] = 1; // touch pages so RSS grows
            keep.add(b);
            if (i % 10 == 0) System.out.println("allocated " + (i * 10) + " MiB");
        }
    }
}
