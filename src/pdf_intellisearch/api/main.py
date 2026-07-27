"""FastAPI application entrypoint. The /query route lands in M2."""

from fastapi import FastAPI

from pdf_intellisearch import __version__

app = FastAPI(title="PDF-IntelliSearch", version=__version__)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
