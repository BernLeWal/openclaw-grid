#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="/opt/models/phi-3.5-mini"
PORT=${VLLM_PORT:-8000}
MAX_TOKENS=${VLLM_MAX_TOKENS:-1024}

if [[ ! -d "${MODEL_DIR}" ]]; then
  echo "[run_vllm] Model directory missing: ${MODEL_DIR}" >&2
  exit 1
fi

echo "[run_vllm] Launching vLLM OpenAI-compatible server on port ${PORT}"
exec python3 -m vllm.entrypoints.openai.api_server \
  --model "${MODEL_DIR}" \
  --host 0.0.0.0 \
  --port "${PORT}" \
  --max-model-len 16384 \
  --max-num-seqs 4 \
  --trust-remote-code \
  --dtype auto \
  --api-key "test-key" \
  --tensor-parallel-size 1 \
  --max-log-len 4096 \
  --max-num-batched-tokens "${MAX_TOKENS}"
