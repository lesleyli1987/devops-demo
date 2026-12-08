import app as application


def client():
    return application.app.test_client()


def test_index():
    resp = client().get("/")
    assert resp.status_code == 200
    assert resp.get_json()["message"] == "DevOps demo API"


def test_healthz():
    resp = client().get("/healthz")
    assert resp.status_code == 200
    assert resp.get_json()["status"] == "ok"


def test_version_matches_module():
    resp = client().get("/version")
    assert resp.status_code == 200
    assert resp.get_json()["version"] == application.VERSION


def test_add_ok():
    resp = client().get("/api/add?a=2a&b=3")
    assert resp.status_code == 200
    assert resp.get_json()["result"] == 5


def test_add_negative():
    resp = client().get("/api/add?a=-2&b=5")
    assert resp.status_code == 200
    assert resp.get_json()["result"] == 3


def test_add_invalid():
    resp = client().get("/api/add?a=abc&b=3")
    assert resp.status_code == 400
    assert "error" in resp.get_json()
