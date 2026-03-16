### NightShift - Autonomous Code Cleanup Test Harness

NightShift is a minimal scaffold to run an autonomous cleanup loop that uses Aider plus a local Ollama model to add type hints and Google-style docstrings to a dummy PDF orchestrator without changing behavior.

### 1. Pull the Ollama model

- Ensure Ollama is installed and running on the host, then pull the model:
  - `ollama pull qwen2.5-coder:32b`

### 2. Build the NightShift Docker image

- From the project root (this directory), build the container image:
  - `docker build -t nightshift-runner .`

### 3. Run the 60-second NightShift test

- From the project root, execute the autonomous cleanup + test pipeline:
  - `./nightshift.sh`
- The script will:
  - Run Aider inside Docker against `pdf_editor/orchestrator.py` using `prompts/strict_cleanup.txt` and the model `ollama/qwen2.5-coder-32b`.
  - Then execute `pytest tests/`, `ruff check pdf_editor/`, and `mypy pdf_editor/` inside the same container to validate the edits.

