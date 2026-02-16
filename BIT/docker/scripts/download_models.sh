#!/usr/bin/env bash
set -euo pipefail

HF_TOKEN_INPUT="${1:-}"  # optional arg (passed from Docker build)
if [[ -z "${HF_TOKEN_INPUT}" && -z "${HF_TOKEN:-}" ]]; then
  echo "[ERROR] HF_TOKEN is not set. Provide it via build-arg or environment." >&2
  exit 1
fi

export HF_TOKEN="${HF_TOKEN_INPUT:-${HF_TOKEN}}"
export HF_HOME="${HF_HOME:-/opt/.cache/huggingface}"
export MODEL_HOME="${MODEL_HOME:-/opt/models}"
mkdir -p "${HF_HOME}" "${MODEL_HOME}"

log() {
  echo "[download_models] $1"
}

# Helper to download a repo using huggingface-cli
hf_download() {
  local repo="$1"
  local target_dir="$2"
  log "Downloading ${repo} -> ${target_dir}"
  huggingface-cli download "${repo}" \
    --local-dir "${target_dir}" \
    --local-dir-use-symlinks False \
    --token "${HF_TOKEN}" \
    --exclude "original/*"
}

LLAMA_SRC_DIR="${MODEL_HOME}/hf-meta-llama-3p1-8b"
LLAMA_GGUF_DIR="${MODEL_HOME}/llama-3.1-8b"
PHI_DIR="${MODEL_HOME}/phi-3.5-mini"

mkdir -p "${LLAMA_SRC_DIR}" "${LLAMA_GGUF_DIR}" "${PHI_DIR}"

log "Fetching Meta Llama 3.1 8B Instruct"
hf_download "meta-llama/Meta-Llama-3.1-8B-Instruct" "${LLAMA_SRC_DIR}"

log "Quantizing Meta Llama 3.1 8B -> GGUF (Q4_K_M)"
python3 /opt/llama.cpp/convert-hf-to-gguf.py \
  --outfile "${LLAMA_GGUF_DIR}/Meta-Llama-3.1-8B-Instruct-Q4_K_M.gguf" \
  --quantize q4_k_m \
  "${LLAMA_SRC_DIR}"

log "Fetching Phi-3.5 mini instruct"
hf_download "microsoft/Phi-3.5-mini-instruct" "${PHI_DIR}"

log "Cleaning temporary HF_TOKEN"
unset HF_TOKEN
