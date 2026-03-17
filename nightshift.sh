#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="nightshift-runner"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BRANCH_NAME="chore/nightshift-cleanup-${TIMESTAMP}"

# --- Safety check: abort if working directory is not clean ---
if [[ -n "$(git status --porcelain)" ]]; then
  echo "ERROR: Working directory is not clean. Commit or stash changes before running NightShift."
  git status --short
  exit 1
fi

# --- Branching ---
git checkout -b "${BRANCH_NAME}"

# --- Phase 1: The Janitor (Aider + pytest + ruff + mypy) ---
docker build -t "${IMAGE_NAME}" .

JANITOR_EXIT=0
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
    PYTHONPATH=/app mypy pdf_editor/" || JANITOR_EXIT=$?

if [[ "${JANITOR_EXIT}" -ne 0 ]]; then
  echo "ERROR: Phase 1 (Janitor) failed. Aborting."
  git checkout master
  git branch -D "${BRANCH_NAME}"
  exit 1
fi

# --- Phase 2: The Architect (vibe report) ---
{
  echo "# NightShift Cleanup Report — ${TIMESTAMP}"
  echo ""
  echo "## Changes (diff stat vs main)"
  echo ""
  git diff master --stat
  echo ""
  echo "## Architectural review (Ollama)"
  echo ""
  ARCH_PROMPT=$(mktemp)
  trap "rm -f ${ARCH_PROMPT}" EXIT
  {
    echo "You are a senior architect. Review this code. Identify bottlenecks, redundant logic, or brittle error handling. Output a concise markdown list. Do not write code."
    echo ""
    echo "Here is the code:"
    echo ""
    cat pdf_editor/orchestrator.py
  } > "${ARCH_PROMPT}"
  ollama run qwen2.5-coder:7b "$(cat "${ARCH_PROMPT}")" >> vibe_report.md
} >> vibe_report.md

# --- Phase 3: The Delivery ---
git add .
git commit -m "chore: nightly vibe cleanup (types and docs)"
git push -u origin "${BRANCH_NAME}"
gh pr create --title "chore: NightShift Cleanup (${TIMESTAMP})" --body-file vibe_report.md --base master
git checkout master

echo "NightShift complete. PR created for ${BRANCH_NAME}."
