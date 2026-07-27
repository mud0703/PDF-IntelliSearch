# syntax=docker/dockerfile:1

# --- builder: resolve and install deps with uv -----------------------------
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim AS builder
WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-install-project --no-dev --extra llm --extra cache --extra observability --extra guardrails

COPY src ./src
RUN uv sync --locked --no-dev --extra llm --extra cache --extra observability --extra guardrails

# --- runtime: slim image, no build toolchain --------------------------------
FROM python:3.12-slim-bookworm AS runtime
WORKDIR /app
ENV PATH="/app/.venv/bin:$PATH" PYTHONUNBUFFERED=1

RUN useradd --create-home --uid 1000 appuser
COPY --from=builder --chown=appuser:appuser /app /app
USER appuser

EXPOSE 8000
CMD ["uvicorn", "pdf_intellisearch.api.main:app", "--host", "0.0.0.0", "--port", "8000"]
