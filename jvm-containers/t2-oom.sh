#!/usr/bin/env bash
# Test 2: heap vs container OOM. Usage: t2-oom.sh <jdk>
cd "$(dirname "$0")"; jdk=${1:-25}
run() { # name, docker limits, java opts..., class
  name=$1; shift; lim=$1; shift
  docker rm -f $name >/dev/null 2>&1
  echo "=== JDK $jdk $name docker[$lim] java[$*]"
  docker run --name $name $lim -v "$PWD/src:/src:ro" eclipse-temurin:$jdk-jdk java "$@" 2>&1 | tail -6
  docker inspect $name --format 'ExitCode={{.State.ExitCode}} OOMKilled={{.State.OOMKilled}}'
  docker rm -f $name >/dev/null
}
L="--memory=512m --memory-swap=512m"
run oom-a "$L" -Xmx1g -cp /src/classes HeapHog
run oom-b "$L" -XX:MaxRAMPercentage=75 -cp /src/classes HeapHog
run oom-c "$L" -XX:MaxRAMPercentage=75 -XX:+ExitOnOutOfMemoryError -cp /src/classes HeapHog
run oom-d "$L" -XX:MaxRAMPercentage=75 -XX:+CrashOnOutOfMemoryError -XX:ErrorFile=/dev/null -cp /src/classes HeapHog
run oom-e "$L" -XX:MaxRAMPercentage=75 -cp /src/classes DirectHog
run oom-f "$L" -XX:MaxRAMPercentage=75 -XX:MaxDirectMemorySize=64m -cp /src/classes DirectHog
run oom-g "$L" -XX:MaxRAMPercentage=75 -Xss1m -cp /src/classes ThreadHog 5000
