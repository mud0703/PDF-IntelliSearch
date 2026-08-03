# PDF-IntelliSearch

Ask natural-language questions over technical PDFs — datasheets, schematics, service manuals — and get an answer with a citation you can verify in one click. Retrieval runs over page *images* (ColPali-style late interaction) instead of OCR'd text, so tables, charts, and diagrams aren't lost before the LLM ever sees them.

> Status: repo scaffold only, no feature code yet. See `docs/SPEC.md` for the full plan and milestone checklist.

## Overview

<!-- One paragraph: the problem, who it's for, what makes this different from classical text-RAG. -->

## Demo

<!-- Loom link / GIF once M8 is done. -->

## Architecture

<!-- Excalidraw PNG + the two swim-lane diagram from docs/SPEC.md once M8 is done. -->

## Results / Evaluation

<!-- Table from docs/eval-results.md: faithfulness, context-precision, answer-relevancy vs. the two baselines, once M7 is done. -->

## Tech stack

- **Retrieval:** ColQwen2.5-v0.2 (colpali-engine) page-image embeddings, Qdrant multi-vector (MaxSim)
- **Generation:** Azure OpenAI GPT-4o (multimodal), Qwen2.5-VL fallback
- **API:** FastAPI, Pydantic
- **UI:** Gradio, SSE streaming
- **Guardrails:** Presidio (PII), topic rail, Ragas faithfulness
- **Cache:** Redis semantic cache
- **Observability:** LangFuse tracing, Ragas nightly eval
- **Infra:** Docker, Azure Blob Storage, Azure Container Apps, GitHub Actions

## Quickstart

```bash
cp .env.example .env   # fill in secrets
make setup              # uv sync
make test                # pytest
make run                 # FastAPI dev server on :8000
```

## Cost

<!-- € per 1k queries, cache on vs off, once M5/M7 are done. -->

## Limitations & roadmap

<!-- Known gaps, what M8/M9 will still not cover. -->

## License

MIT
