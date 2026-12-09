#!/bin/bash
# usage: bench.sh <variant>   (pip | uv-single | uv-multi | uv-distroless)
set -u
W="$(cd "$(dirname "$0")" && pwd)"
V=$1; T=uvlab-$V:latest; cd $W
mkdir -p logs
reset_app() { cp states/base/pyproject.toml states/base/uv.lock states/base/requirements.txt app/; cp states/base/__init__.py app/src/hello_api/__init__.py; }
b() { # scenario
  local s=$1 t0 t1 rc
  t0=$(date +%s.%N)
  docker buildx build --builder uvlab --progress=plain -f Dockerfile.$V -t $T --load app > logs/$V-$s.log 2>&1; rc=$?
  t1=$(date +%s.%N)
  printf "%s\t%s\t%.1f\trc=%s\t%s\n" "$V" "$s" "$(echo "$t1 - $t0" | bc)" "$rc" "$(docker image inspect $T --format '{{.Size}}' 2>/dev/null)" | tee -a results.tsv
}
reset_app
docker buildx prune --builder uvlab -af > /dev/null
docker buildx build --builder uvlab -q -f Dockerfile.warm app > /dev/null   # pre-pull base images only
b cold
b nochange
echo "# touched $(date)" >> app/src/hello_api/__init__.py
b code-change
cp states/plus/pyproject.toml states/plus/uv.lock states/plus/requirements.txt app/
b add-dep
reset_app
