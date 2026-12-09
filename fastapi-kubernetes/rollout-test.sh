#!/bin/bash
# usage: rollout-test.sh <label> [extra oha flags]
set -u
cd "$(dirname "$0")"
export KUBECONFIG=${KUBECONFIG:-$PWD/kubeconfig}   # a kubeconfig for the kind cluster only
K=${KUBECTL:-kubectl}
label=$1; shift
out=results/rollout-$label.txt
mkdir -p "$(dirname "$out")"
$K rollout status deploy/fastapi-demo --timeout=120s >/dev/null
# wait until old pods have fully gone, so a previous rollout cannot leak into this run
until [ "$($K get pods -l app=fastapi-demo --no-headers | wc -l)" -eq 3 ]; do sleep 2; done; sleep 5
$K exec toolbox -- oha -z 90s -c 10 -q 200 --no-tui "$@" http://fastapi-demo/ > "$out" 2>&1 &
pid=$!
sleep 5
start=$(date +%s)
$K rollout restart deploy/fastapi-demo >/dev/null
$K rollout status deploy/fastapi-demo --timeout=180s >/dev/null
echo "rollout took $(( $(date +%s) - start ))s" >> "$out.meta"
wait $pid
cat "$out.meta"; rm "$out.meta"
grep -E 'Success rate|Total:|Requests/sec' "$out"
sed -n '/Status code distribution/,$p' "$out"
