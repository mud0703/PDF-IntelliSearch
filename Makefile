.PHONY: setup test lint run eval

setup:
	uv sync --extra dev

test:
	uv run pytest -v

lint:
	uv run ruff check .
	uv run mypy src

run:
	uv run uvicorn pdf_intellisearch.api.main:app --reload --host 0.0.0.0 --port 8000

eval:
	@echo "Eval harness not implemented yet (M7) — see docs/eval-results.md and pdf_intellisearch/evaluation/ragas_eval.py"
