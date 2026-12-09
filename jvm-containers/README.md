# JVM memory and CPU in containers

Files behind [Java on Kubernetes: JVM memory and CPU in containers, tested on JDK 17, 21 and 25](https://www.oreonit.com/java-kubernetes-jvm-memory-cpu-containers/).

Versions: Eclipse Temurin 17.0.21.1+2, 21.0.13.1+2 and 25.0.5.1+2 (`eclipse-temurin:<n>-jdk`), Docker 27.3.1,
cgroup v2. Everything ran in Docker with `--memory`, `--memory-swap` and `--cpus`, not on a cluster.

## Files

- `src/`: the test classes. `Info` prints what the JVM detected, `HeapHog` fills the heap, `DirectHog` fills direct
  buffers, `ThreadHog` starts threads, `CpuBench` runs a parallel stream, `Hello` is a one-endpoint HTTP server and
  `CfTest` shows which thread runs `CompletableFuture` tasks.
- `t1-awareness.sh` to `t4-nmt.sh`: the test scripts.
- `out/`: their output. `t6-recheck.txt` holds the later checks (CompletableFuture on each JDK, direct buffers with
  `ExitOnOutOfMemoryError`, the swap setting).
- `k8s-deployment.yaml`: the starting point from the post. It was not applied to a cluster.

## Run it

```bash
docker run --rm -v "$PWD/src:/work" -w /work eclipse-temurin:25-jdk \
  sh -c 'javac --release 17 -d classes *.java'
./t1-awareness.sh
docker run --rm --memory=1g --memory-swap=1g --cpus=2 -v "$PWD/src:/src:ro" \
  eclipse-temurin:25-jdk java -cp /src/classes CfTest
```
