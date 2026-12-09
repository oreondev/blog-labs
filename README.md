# Blog labs

Test code and raw results behind the tested posts on the [Oreon IT blog](https://www.oreonit.com/blog/).
Each folder holds what we ran and what came out, so you can check a number or repeat a test.

| Folder | Post | What is in it |
|---|---|---|
| [`uv-docker-ci`](uv-docker-ci/) | [uv in production: Python Docker images, CI caching and lock files](https://www.oreonit.com/python-uv-docker-ci-production/) | The FastAPI test app, six Dockerfiles (pip, pip with a cache mount, uv single-stage, multi-stage, distroless), the build timing script, build logs |
| [`fastapi-kubernetes`](fastapi-kubernetes/) | [Deploying FastAPI on Kubernetes](https://www.oreonit.com/fastapi-kubernetes-deployment-guide/) | The app, Dockerfile, kind config, manifests (Deployment, HPA, PodDisruptionBudget, NetworkPolicy, OpenTelemetry Collector), load test scripts, oha and log output |
| [`jvm-containers`](jvm-containers/) | [Java on Kubernetes: JVM memory and CPU in containers](https://www.oreonit.com/java-kubernetes-jvm-memory-cpu-containers/) | Java test classes, the Docker test scripts, output for JDK 17, 21 and 25 |

## Read this first

- These are lab files, not a product. Scripts assume Linux, Docker and a shell, and were run once or twice on one
  shared workstation on 9 December 2026. Timings show direction, not absolute speed.
- Results are kept as they came out, including the runs that did not go cleanly. The posts say which ones.
- Tool versions are in each folder's README. Newer versions may behave differently; that is the point of keeping
  the versions next to the results.

Found a mistake? Please open an issue.

## Licence

MIT, see [LICENSE](LICENSE).
