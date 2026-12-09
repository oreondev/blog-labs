import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.List;

// Allocates 10 MiB direct (off-heap) buffers; heap stays almost empty.
public class DirectHog {
    public static void main(String[] args) throws Exception {
        List<ByteBuffer> keep = new ArrayList<>();
        long mib = 1024 * 1024;
        System.out.println("maxMemory(MiB)=" + Runtime.getRuntime().maxMemory() / mib);
        for (int i = 1; ; i++) {
            ByteBuffer b = ByteBuffer.allocateDirect(10 * 1024 * 1024);
            for (int j = 0; j < b.capacity(); j += 4096) b.put(j, (byte) 1);
            keep.add(b);
            if (i % 10 == 0) System.out.println("direct allocated " + (i * 10) + " MiB");
        }
    }
}
