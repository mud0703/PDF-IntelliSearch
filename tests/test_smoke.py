from fastapi.testclient import TestClient

from pdf_intellisearch import __version__
from pdf_intellisearch.api.main import app


def test_package_version() -> None:
    assert __version__ == "0.1.0"


def test_health_endpoint() -> None:
    client = TestClient(app)
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
