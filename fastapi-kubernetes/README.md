# FastAPI on Kubernetes

Files behind [Deploying FastAPI on Kubernetes: probes, graceful shutdown, autoscaling and OpenTelemetry](https://www.oreonit.com/fastapi-kubernetes-deployment-guide/).

Versions: kind v0.33.0, Kubernetes v1.37.0, FastAPI 0.166.0, uvicorn 0.56.0, Python 3.14.11, OpenTelemetry Python
1.46.1 with instrumentation 0.67b1, OpenTelemetry Collector contrib 0.166.0, metrics-server v0.9.1, oha 1.17.0.

## Files

- `app/`: the service (`app/main.py`), `pyproject.toml`, `uv.lock` and two Dockerfiles.
  - `Dockerfile` is the one in the post: one Python base image for both stages, files owned by root. It was built
    and run in Docker after the cluster tests.
  - `Dockerfile.as-deployed` is the image the cluster tests actually ran (builder on the uv image's Python 3.14.10,
    runtime on 3.14.11).
  - `main.py` has two `/debug/...` endpoints that break the probes on purpose. Do not ship those.
- `kind.yaml`: one control-plane node and one worker.
- `k8s/`: Deployment and Service, HPA, PodDisruptionBudget, NetworkPolicy, the OpenTelemetry Collector, the patch
  that turns on instrumentation, the multi-worker test pod and the upstream metrics-server manifest.
- `toolbox/Dockerfile`: the small image the load tests ran from, inside the cluster.
- `rollout-test.sh`, `hpa-test.sh`: the load tests.
- `results/`: oha output for every rollout run, the HPA timeline and events, shutdown logs and Collector output.

## Run it

```bash
kind create cluster --name fastapi-lab --config kind.yaml --kubeconfig ./kubeconfig
export KUBECONFIG=$PWD/kubeconfig
docker build -t fastapi-demo:0.1.0 app && kind load docker-image fastapi-demo:0.1.0 --name fastapi-lab
kubectl apply -f k8s/deployment.yaml -f k8s/pdb.yaml
./rollout-test.sh with-prestop
```

The scripts expect a `toolbox` pod with `oha` in the cluster (build `toolbox/`, load it into kind and run it as a
pod named `toolbox`; the oha binary is not included). On kind, metrics-server needs `--kubelet-insecure-tls`; that
flag is for test clusters only.

## Notes

- "Aborted due to deadline" in the oha output counts requests still in flight when the 90-second window closed.
  They are not failures.
- `rollout-with-prestop.txt` and `rollout-with-prestop-2.txt` are the two runs that were not clean; the post
  explains why.
