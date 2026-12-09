from fastapi.testclient import TestClient

from hello_api import app

client = TestClient(app)


def test_healthz():
    r = client.get("/healthz")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_hello():
    r = client.get("/hello/oreon")
    assert r.json() == {"message": "Hello, oreon"}
