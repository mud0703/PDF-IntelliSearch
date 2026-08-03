# PDF-IntelliSearch

## What this is
Multimodal RAG over technical PDFs — page-image retrieval (ColPali/ColQwen) + a vision-LLM (GPT-4o), answers cite the exact source page. Portfolio project — code quality is the product.

## Stack
Python 3.12, uv, FastAPI, Qdrant (multi-vector), colpali-engine + ColQwen2.5-v0.2, Azure OpenAI (GPT-4o), Gradio, Redis (semantic cache), LangFuse, Ragas,
Docker, GitHub Actions, Azure (Container Apps, Blob Storage, Key Vault).

## Layout
- src/pdfintellisearch/   application code (no logic in notebooks)
- tests/                  pytest; mirror src structure
- infra/                  Bicep / Container Apps YAML
- notebooks/              exploration only, max 2 files (00_rag_fundamentals.ipynb, 01_colpali_retrieval_check.ipynb)
- docs/SPEC.md            the scoped spec — read this first in every session

## Commands
- make setup        create venv, install deps
- make test         pytest -x -q      ← run before claiming any task done
- make lint         ruff check + ruff format --check
- make run          local dev server (FastAPI + Gradio)
- make eval         run the Ragas evaluation harness, writes docs/eval-results.md

## Rules
- Type hints everywhere; pydantic models at all API boundaries (esp. `QueryResponse`).
- Never hardcode secrets; read from .env (python-dotenv). .env is gitignored.
- All LLM calls go through src/pdfintellisearch/llm.py with retry + LangFuse tracing.
- Conventional commits (feat:, fix:, chore:).
- NEVER run: terraform apply, aws/az/gcloud mutating commands, docker push.
  Print the command and ask me instead.
- Cost awareness: prefer cheap models in tests; mock LLM calls in unit tests.
- Retrieval stays image-native; never silently fall back to OCR'd text outside of eval-only paths.
- Every guardrail (Presidio input redaction, topic rail, Ragas output faithfulness check) must fail closed, not open.