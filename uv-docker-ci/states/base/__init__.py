import platform

from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="hello-api")


class Health(BaseModel):
    status: str
    python: str


@app.get("/healthz")
def healthz() -> Health:
    return Health(status="ok", python=platform.python_version())


@app.get("/hello/{name}")
def hello(name: str) -> dict[str, str]:
    return {"message": f"Hello, {name}"}


def main() -> None:
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8000)
