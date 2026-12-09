#!/usr/bin/env bash
# Test 1 + 3: what each JDK detects under a given docker memory/CPU limit.
cd "$(dirname "$0")"
for jdk in 17 21 25; do
  for lim in "512m 1.5" "2g 0.5" "1g 2" "2g 2" "4g 4"; do
    set -- $lim; mem=$1; cpu=$2
    for extra in "" "-XX:MaxRAMPercentage=75"; do
      echo "=== JDK $jdk --memory=$mem --cpus=$cpu opts='$extra'"
      docker run --rm --memory=$mem --memory-swap=$mem --cpus=$cpu -v "$PWD/src:/src:ro" eclipse-temurin:$jdk-jdk \
        sh -c "java $extra -XX:+PrintFlagsFinal -version 2>/dev/null | grep -E ' (MaxHeapSize|InitialHeapSize|MaxRAM|MaxRAMPercentage|ActiveProcessorCount|UseSerialGC|UseG1GC|UseParallelGC|UseZGC) ' | awk '{print \$2\"=\"\$4}' | tr '\n' ' '; echo; java $extra -cp /src/classes Info | tr '\n' ' '; echo"
    done
  done
done
