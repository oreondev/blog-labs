#!/usr/bin/env bash
# Thread-heavy case at 512m with NMT: snapshot jcmd every ~0.3 s, keep the last one before the kill.
cd "$(dirname "$0")"; jdk=${1:-25}; name=nmt-threads-$jdk
docker rm -f $name >/dev/null 2>&1
docker run -d --name $name --memory=512m --memory-swap=512m -v "$PWD/src:/src:ro" eclipse-temurin:$jdk-jdk \
  java -XX:NativeMemoryTracking=summary -XX:MaxRAMPercentage=75 -Xss1m -cp /src/classes ThreadHog 5000 >/dev/null
last=""
while [ "$(docker inspect -f '{{.State.Running}}' $name)" = true ]; do
  s=$(docker exec $name sh -c 'echo "memory.current(before jcmd)=$(cat /sys/fs/cgroup/memory.current)"; jcmd 1 VM.native_memory summary; echo "memory.current(after jcmd)=$(cat /sys/fs/cgroup/memory.current)"' 2>/dev/null) && [ -n "$s" ] && last=$s
  sleep 0.3
done
echo "=== JDK $jdk ThreadHog 512m MaxRAMPercentage=75 -Xss1m (last NMT snapshot before exit)"
echo "$last" | grep -E "memory.current|^Total|Java Heap \(|Thread \(|threads #|stack:|Code \(|Class \(|GC \(|Shared class"
docker logs $name 2>&1 | tail -1
docker inspect $name --format 'ExitCode={{.State.ExitCode}} OOMKilled={{.State.OOMKilled}}'
docker rm -f $name >/dev/null
