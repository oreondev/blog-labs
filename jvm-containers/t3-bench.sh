#!/usr/bin/env bash
# Test 3b: parallel-stream CPU workload under different CPU quotas (JDK 25). Reports cgroup throttling.
cd "$(dirname "$0")"
for cfg in "--cpus=1|" "--cpus=2|" "--cpus=4|" "--cpus=1|-XX:ActiveProcessorCount=8" "--cpuset-cpus=0-3|"; do
  lim=${cfg%%|*}; opt=${cfg#*|}
  echo "=== JDK 25 $lim --memory=2g java[$opt]"
  docker run --rm $lim --memory=2g --memory-swap=2g -v "$PWD/src:/src:ro" eclipse-temurin:25-jdk \
    sh -c "java $opt -cp /src/classes CpuBench 3000000; grep -E 'nr_periods|nr_throttled|throttled_usec|usage_usec' /sys/fs/cgroup/cpu.stat | tr '\n' ' '; echo"
done
