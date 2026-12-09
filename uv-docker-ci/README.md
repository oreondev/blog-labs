# uv in production: Docker images, CI and lock files

Files behind [uv in production: Python Docker images, CI caching and lock files](https://www.oreonit.com/python-uv-docker-ci-production/).

Versions: uv 0.13.13, python:3.13-slim (3.13.18), python:3.14-slim (3.14.11), Docker 27.3.1, BuildKit v0.35.1,
pip 26.2.2, FastAPI 0.166.0, uvicorn 0.56.0, pydantic 2.14.4.

## Files

- `app/`: the test service (`src/hello_api/__init__.py`), its tests, `pyproject.toml`, `uv.lock`, the exported
  `requirements.txt` and the GitHub Actions workflow from the post (`app/.github/workflows/`; it does not run in
  this repository because it is not at the repository root).
- `Dockerfile.pip`, `Dockerfile.pip-cache`, `Dockerfile.uv-single`, `Dockerfile.uv-multi`,
  `Dockerfile.uv-distroless`: the variants in the results table. `Dockerfile.warm` only pulls base images.
- `gotchas/`: the deliberately broken variants (Python downloads allowed, no `UV_LINK_MODE`, a workflow with a typo).
- `states/`: the two project states the timing script switches between (`base`, and `plus` with one more dependency).
- `bench.sh`: builds one variant four times (cold, no change, code change, one dependency added).
- `results/`: the timing tables and full build logs for both rounds, plus the later pip re-test with a cache mount.

## Run it

```bash
docker buildx create --name uvlab --driver docker-container
./bench.sh uv-multi        # or pip, pip-cache, uv-single, uv-distroless
cat results.tsv            # variant, scenario, seconds, exit code, image size in bytes
```

`bench.sh` empties the `uvlab` builder's cache before each cold build. It does not touch your default builder.

## Notes

- Image sizes are bytes from `docker image inspect`, uncompressed.
- The cold builds in `results-pip-recheck.tsv` ran on a slow network and are not used in the post.
