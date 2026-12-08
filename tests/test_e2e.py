import os

import pytest
import requests

BASE_URL = os.environ.get("BASE_URL", "http://127.0.0.1:8000").rstrip("/")
EXPECTED_VERSION = os.environ.get("EXPECTED_VERSION")


def test_healthz():
    resp = requests.get(f"{BASE_URL}/healthz", timeout=5)
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_version():
    resp = requests.get(f"{BASE_URL}/version", timeout=5)
    assert resp.status_code == 200
    version = resp.json()["version"]
    assert version
    if EXPECTED_VERSION:
        assert version == EXPECTED_VERSION, (
            f"version mismatch: got {version}, expected {EXPECTED_VERSION}"
        )


@pytest.mark.parametrize(
    ("a", "b", "expected"),
    [
        (2, 3, 5),
        (-2, 5, 3),
        (0, 0, 0),
        (1.5, 2.5, 4),
    ],
)
def test_add(a, b, expected):
    resp = requests.get(f"{BASE_URL}/api/add", params={"a": a, "b": b}, timeout=5)
    assert resp.status_code == 200
    assert resp.json()["result"] == expected


def test_invalid_input():
    resp = requests.get(f"{BASE_URL}/api/add", params={"a": "abc", "b": 3}, timeout=5)
    assert resp.status_code == 400
