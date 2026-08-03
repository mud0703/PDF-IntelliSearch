# docs/SPEC.md — PDF-IntelliSearch

## Problem statement
Industrial OEMs sit on mountains of technical PDFs — datasheets, exploded-view drawings, electrical schematics, service manuals — where tables, charts, and diagrams carry as much meaning as prose. Classical text-RAG (OCR → chunk → embed → retrieve) systematically loses that visual information. PDF-IntelliSearch is a web app where an engineer uploads a technical PDF and asks natural-language questions; retrieval happens over **page images** using ColPali-style late-interaction embeddings, generation happens through a vision-LLM (GPT-4o primary, Qwen2.5-VL fallback), and every answer cites the exact source page with a click-through.

## Target user story
> As a **service engineer at an industrial OEM**, when I need to find a torque spec or a wiring layout inside a 400-page manual I've never opened, I want to **ask in plain English and get an answer with a citation I can verify in one click** — so I stop scrolling PDFs and start fixing machines.

## Architecture — components & data flow
Two swim-lanes, left-to-right.

**Ingest lane:**
```
PDF upload → Azure Blob Storage → pdf2image worker (containerised)
  → ColQwen2.5-v0.2 embeddings → Qdrant multi-vector collection
     (page_id → N×D vectors + thumbnail URL)
```

**Query lane:**
```
User question → FastAPI /query → input guardrail (Presidio + topic rail)
  → ColQwen query embedding → Qdrant top-K page search
  → Azure OpenAI GPT-4o multimodal call (question + K page images)
  → structured Pydantic QueryResponse
  → output guardrail (Ragas faithfulness at inference)
  → SSE stream to Gradio UI → LangFuse trace
```

**Cross-cutting:**
- Semantic cache (Redis) in front of the LLM
- Secrets via `.env` + Azure Key Vault refs
- Observability: LangFuse traces + Ragas nightly eval
- Deployed to Azure Container Apps

## Milestone checklist (14 days, ~20 h at 10 h/week)

- [ ] **M0 — Day 0 prep (~4 h, before Day 1):** `notebooks/00_rag_fundamentals.ipynb` — plain text-RAG from scratch (raw Qdrant + OpenAI SDK, chunking, hybrid BM25+dense with RRF, bge-reranker-v2). Exists so I can whiteboard vanilla RAG blind in an interview.
- [ ] **M1 — Days 1–2 (~3 h):** Repo scaffold, Qdrant in Docker, colpali-engine + ColQwen loaded, 3 sample PDFs indexed, top-K retrieval verified visually in a notebook.
- [ ] **M2 — Days 3–4 (~3 h):** Azure OpenAI GPT-4o multimodal call — page images in the message payload; `POST /query` in FastAPI returning `QueryResponse` (Pydantic).
- [ ] **M3 — Days 5–6 (~3 h):** Gradio UI with page-thumbnail carousel + SSE token streaming; click-through to original PDF page.
- [ ] **M4 — Day 7 (~2 h):** Guardrails — Presidio PII redaction on input, topic rail on input, Ragas faithfulness at inference returned in the response.
- [ ] **M5 — Days 8–9 (~3 h):** Semantic cache (Redis vector cache) in front of the LLM; measure hit-rate and € saving on a replay of 50 queries.
- [ ] **M6 — Day 10 (~2 h):** Multi-stage Dockerfile, deploy to Azure Container Apps, Azure Blob upload wired, GitHub Actions CI (lint + test + build image).
- [ ] **M7 — Days 11–12 (~3 h):** LangFuse tracing on every LLM call; 25-question gold set; run Ragas (faithfulness, context-precision, answer-relevancy); results table in `docs/eval-results.md`; `make eval` gates CI.
- [ ] **M8 — Day 13 (~1 h):** 2–3 min demo video (Loom), README polish, architecture PNG (Excalidraw).
- [ ] **M9 — Day 14 (~1 h):** LinkedIn post + retro.

## Definition of done

1. Public GitHub repo; `make setup && make run` works on a fresh clone.
2. Live demo URL on Azure Container Apps.
3. `docs/eval-results.md` with **faithfulness ≥ 0.85** and **context-precision ≥ 0.80** on the 25-question gold set.
4. **p95 end-to-end latency < 6 s** on a 50-page PDF, measured not claimed.
5. **Cost per 1k queries** measured and stated, with caching on vs off.
6. LangFuse dashboard link with ≥ 100 real traces.
7. README passes the Recruiter-Signal Review Prompt (Execution Playbook §4.7).

## Evaluation plan

**Dataset:** 3 publicly downloadable technical PDFs (Bosch Rexroth datasheets, ABB drive manuals, Siemens component catalogues — verify licence permits redistribution in the repo; if not, ship a small excerpt + a `download.sh` that fetches originals). Target ~600 pages total. 25 hand-written Q&A pairs balanced across text-heavy, table-heavy, and diagram-heavy questions.

**Metrics:**
| Metric | Tool | Target |
|---|---|---|
| Faithfulness | Ragas | ≥ 0.85 |
| Context-precision | Ragas | ≥ 0.80 |
| Answer-relevancy | Ragas | ≥ 0.80 |
| p95 latency (50-page PDF) | measured | < 6 s |
| Cost per 1k queries | measured | stated w/ cache on/off |
| Cache hit-rate | Redis metrics | stated |

**Baselines to beat:**
- (a) Plain text-RAG from M0 notebook (BM25 + dense + rerank)
- (b) ColPali retrieval only + GPT-4o with no guardrails or cache

Report all three side-by-side in `docs/eval-results.md`.

**Success target:** ColPali+GPT-4o beats plain text-RAG by **≥ 15 pp on context-precision for diagram/table questions** and **≥ 5 pp on faithfulness overall**.

---

## Top 5 technical unknowns — de-risk each in < 1 h

1. **Does Azure OpenAI GPT-4o actually accept multiple images per message at useful quality/cost?**
   The whole architecture hinges on this.
   **De-risk (30 min):** one `chat.completions.create` call with 5 page images + one question via the Azure OpenAI SDK. Measure latency, tokens, and whether it hallucinates when the answer isn't in the images.

2. **ColQwen2.5-v0.2 memory footprint + inference latency on a laptop / cheap Azure VM.**
   **De-risk (45 min):** `pip install colpali-engine`, index a 50-page PDF locally, measure peak RAM/VRAM and query latency. If CPU-only > 3 s, decide upfront that dev needs a GPU box (Modal / g4dn). Don't discover this on Day 8. (Note: `byaldi`, the wrapper originally planned here, cannot load ColQwen2.5 — see M1 notebook — so this de-risk uses `colpali-engine` directly.)

3. **Qdrant multi-vector schema for ColPali (many vectors per page, MaxSim scoring).**
   Wrong schema silently kills recall and you'll blame the model.
   **De-risk (30 min):** create a `MULTI_VECTOR` named-vectors collection with the MaxSim comparator, index 3 pages, run a targeted query, manually inspect that the top-1 page is correct.

4. **Ragas on multimodal — does `faithfulness` work when "context" is images, not text?**
   Likely not out of the box.
   **De-risk (45 min):** run Ragas text faithfulness against OCR'd text of the same retrieved pages. If it works, keep OCR'd text alongside the image *for eval only* — retrieval stays image-native. If not, use Claude Sonnet as LLM-as-judge and document it clearly in the README.

5. **Azure Container Apps cold-start with a colpali-engine image (PyTorch + transformers + poppler = large).**
   Cold starts > 60 s make a live demo look broken.
   **De-risk (30 min):** `docker image ls` after local build. If > 4 GB, plan a two-service split (embedding worker separate from query API) now, not during M6.

---

## Accounts, keys, and quotas — set up before Day 1

| Service | Purpose | Free-tier note |
|---|---|---|
| **Azure subscription** | ACA, Blob, Key Vault | New account = €200 credit / 30 days (verify current offer). |
| **Azure OpenAI** + **GPT-4o deployment** | Vision-LLM | Not free; budget €5–15 total. Verify access requirements for your tenant type before Day 1. Use Sweden Central or West Europe (check GPT-4o availability at time of setup). |
| **HuggingFace account + token** | Pull `vidore/colqwen2.5-v0.2` | Free. Accept the model licence once before Day 1. |
| **LangFuse Cloud** (cloud.langfuse.com) | Traces, evals, prompt versioning | Free tier sufficient for this project. |
| **GitHub** repo + Actions | CI + README | Free for public repos. |
| **GHCR** | Image hosting for ACA | Free for public. Simpler than Docker Hub. |
| **Qdrant** | Vector DB | Self-hosted in Docker — no account needed. Skip Qdrant Cloud for P1. |
| **Redis** | Semantic cache | Local Docker for dev; Azure Cache for Redis Basic (~€15/mo) for deployment, or use an in-process dict and note "production would use Redis". |
| **Presidio** | PII redaction | Python lib, no account. |

**Budget guardrail:** set an Azure spending alert at **€30** before deploying anything. Set a hard-stop alert at **€80**.

---

## Risks

1. **Azure OpenAI image cost worse than assumed** — if the de-risk (Unknown #1) fails, swap to Gemini 2.5 Flash on Vertex AI (same architecture, different LLM adapter). Decide before M2, not after.
2. **Ragas multimodal gap is deeper than the OCR fallback covers** — use Claude Sonnet as LLM-as-judge; mark it explicitly in the README. Do not pretend Ragas is scoring something it isn't.
3. **10 h/week slips** — if M0 or Azure access approval runs long, cut M5 (semantic cache → in-process dict) before cutting M7. Never ship without the evaluation numbers.
