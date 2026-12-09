#!/bin/bash
# 4 minutes of load on /work, then watch scale-down; one line every 15 s.
cd "$(dirname "$0")"
export KUBECONFIG=${KUBECONFIG:-$PWD/kubeconfig}   # a kubeconfig for the kind cluster only
K=${KUBECTL:-kubectl}
R=results
$K exec toolbox -- oha -z 240s -c 16 --no-tui http://fastapi-demo/work > $R/hpa-oha.txt 2>&1 &
t0=$(date +%s)
echo "t(s) utc cpu/target desired current ready_pods" > $R/hpa-timeline.txt
while [ $(( $(date +%s) - t0 )) -le 840 ]; do
  s=$($K get hpa fastapi-demo -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}% {.status.desiredReplicas} {.status.currentReplicas}')
  ready=$($K get deploy fastapi-demo -o jsonpath='{.status.readyReplicas}')
  echo "$(( $(date +%s) - t0 )) $(date -u +%T) $s $ready" >> $R/hpa-timeline.txt
  sleep 15
done
$K describe hpa fastapi-demo | sed -n '/Events/,$p' > $R/hpa-events.txt
