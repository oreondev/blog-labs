#!/usr/bin/env bash
# Test 4: small HTTP server at a 1 GiB limit, NMT summary after light load. Usage: t4-nmt.sh <jdk> <label> <java opts...>
cd "$(dirname "$0")"; jdk=$1; label=$2; shift 2
name=nmt-$jdk-$label
docker rm -f $name >/dev/null 2>&1
docker run -d --name $name --memory=1g --memory-swap=1g --cpus=2 -p 127.0.0.1:19090:9090 \
  -v "$PWD/src:/src:ro" eclipse-temurin:$jdk-jdk \
  java -XX:NativeMemoryTracking=summary "$@" -cp /src/classes Hello >/dev/null
until curl -sf http://127.0.0.1:19090/hello >/dev/null; do sleep 0.3; done
start=$(date +%s.%N)
for i in $(seq 1 2000); do curl -s http://127.0.0.1:19090/hello >/dev/null; done
end=$(date +%s.%N)
echo "=== JDK $jdk $label opts[$*] 2000 sequential curl requests in $(echo "$end - $start" | bc) s"
docker logs $name 2>&1 | head -3
docker exec $name sh -c 'echo "cgroup memory.current=$(cat /sys/fs/cgroup/memory.current) memory.max=$(cat /sys/fs/cgroup/memory.max)"; grep -E "^(anon|file) " /sys/fs/cgroup/memory.stat | tr "\n" " "; echo; echo "VmRSS: $(grep VmRSS /proc/1/status)"'
docker exec $name jcmd 1 VM.native_memory summary
docker rm -f $name >/dev/null
