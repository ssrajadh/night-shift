#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="nightshift-runner"

docker build -t "${IMAGE_NAME}" .

docker run --rm \
  --network host \
  -v "$(pwd)":/app \
  -w /app \
  "${IMAGE_NAME}" \
  bash -lc "aider --model ollama/qwen2.5-coder:7b \
    --yes \
    --message-file prompts/strict_cleanup.txt \
    pdf_editor/orchestrator.py && \
    PYTHONPATH=/app pytest tests/ && \
    ruff check pdf_editor/ && \
    PYTHONPATH=/app mypy pdf_editor/"

