import asyncio
import hashlib
import logging
import os
import signal
from contextlib import asynccontextmanager

from fastapi import FastAPI, Response

log = logging.getLogger("uvicorn.error")

STARTUP_SECONDS = float(os.getenv("STARTUP_SECONDS", "10"))

state = {"ready": False, "draining": False, "live": True}


async def warm_up() -> None:
    # Stand-in for real startup work: loading a model, warming caches, migrations check.
    await asyncio.sleep(STARTUP_SECONDS)
    state["ready"] = True
    log.info("warm-up finished, readiness now 200")


def chain_sigterm() -> None:
    # Uvicorn installs its own SIGTERM handler before lifespan startup runs.
    # Wrap it: flip readiness to 503 first, then let uvicorn shut down as usual.
    previous = signal.getsignal(signal.SIGTERM)

    def on_sigterm(signum, frame):
        state["draining"] = True
        log.info("SIGTERM received, readiness now 503")
        if callable(previous):
            previous(signum, frame)

    signal.signal(signal.SIGTERM, on_sigterm)


@asynccontextmanager
async def lifespan(app: FastAPI):
    chain_sigterm()
    task = asyncio.create_task(warm_up())
    yield
    task.cancel()


app = FastAPI(lifespan=lifespan)


@app.get("/")
def root():
    return {"service": "fastapi-k8s-demo", "pod": os.getenv("HOSTNAME", "local")}


@app.get("/healthz")
def healthz(response: Response):
    # Liveness: is the process able to answer at all? No database, no downstream calls.
    if not state["live"]:
        response.status_code = 500
        return {"status": "broken"}
    return {"status": "ok"}


@app.get("/readyz")
def readyz(response: Response):
    # Readiness: should this pod get traffic right now?
    if not state["ready"] or state["draining"]:
        response.status_code = 503
        return {"ready": False, "draining": state["draining"]}
    return {"ready": True}


@app.get("/work")
def work(rounds: int = 100000):
    # CPU-bound on purpose: a plain def runs in the threadpool, the GIL keeps it on one core.
    digest = b"seed"
    for _ in range(rounds):
        digest = hashlib.sha256(digest).digest()
    return {"rounds": rounds, "digest": digest.hex()[:16]}


# Demo-only switches to break the probes on purpose. Do not ship these.
@app.post("/debug/readiness/{value}")
def set_ready(value: bool):
    state["ready"] = value
    return state


@app.post("/debug/liveness/{value}")
def set_live(value: bool):
    state["live"] = value
    return state
