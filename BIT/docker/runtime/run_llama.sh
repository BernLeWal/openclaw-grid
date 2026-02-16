#!/usr/bin/env bash
set -euo pipefail

MODEL_PATH="/opt/models/llama-3.1-8b/Meta-Llama-3.1-8B-Instruct-Q4_K_M.gguf"
CTX=${LLAMA_CONTEXT:-8192}
THREADS=${LLAMA_THREADS:-8}
PORT=${LLAMA_PORT:-8080}
GPU_LAYERS=${LLAMA_GPU_LAYERS:-60}

if [[ ! -f "${MODEL_PATH}" ]]; then
  echo "[run_llama] Model not found at ${MODEL_PATH}" >&2
  exit 1
fi

echo "[run_llama] Starting llama.cpp server on port ${PORT}"
exec /opt/llama.cpp/build/bin/server \
  -m "${MODEL_PATH}" \
  -c "${CTX}" \
  -ngl "${GPU_LAYERS}" \
  -t "${THREADS}" \
  --host 0.0.0.0 \
  --port "${PORT}" \
  --timeout 180 \
  --n-predict 1024
