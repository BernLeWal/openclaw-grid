# OpenClaw Agent BIT

This project builds a single CUDA-enabled base image that bundles **llama.cpp** and **vLLM** plus
the two models we agreed on:

| Role        | Model ID                               | Format | Notes |
|-------------|-----------------------------------------|--------|-------|
| Primary     | `meta-llama/Meta-Llama-3.1-8B-Instruct` | GGUF   | Quantized to `Q4_K_M` for llama.cpp |
| Fallback    | `microsoft/Phi-3.5-mini-instruct`       | HF repo | Served through vLLM |

The build downloads both model repositories and performs the GGUF conversion for Llama 3.1 at image-build time.

On top of this base image openClaw will be installed.

## Repository layout

```
├── docker-compose.yml        # multi-service stack
├── docker/
│   ├── Dockerfile            # CUDA 13.1 base image, llama.cpp + vLLM
│   ├── runtime/
│   │   ├── run_llama.sh
│   │   └── run_vllm.sh
│   └── scripts/
│       └── download_models.sh
├── .env.template             # copy to .env and fill in secrets/overrides
└── docs/README.md            # this file
```

## Prerequisites

1. **NVIDIA driver** supporting CUDA 13.1 on the host.
    - check the supported CUDA version with 'nvidia-smi'
2. **Docker Engine** + **docker compose plugin**.
3. **Hugging Face access token** with acceptance for Meta Llama 3.1 8B Instruct. Phi-3.5 mini is public but still uses the token.
    - see https://huggingface.co/settings/gated-repos
4. Enable BuildKit for secret-friendly builds (`export DOCKER_BUILDKIT=1`).

## Configure secrets

1. `cp .env.template .env`
2. Edit `.env` and set `HF_TOKEN=hf_xxx`. Add optional overrides (`LLAMA_CONTEXT`, etc.).

> The compose file passes `HF_TOKEN` as a build arg. To avoid leaving the token in image layers,
> build with BuildKit and `--secret id=HF_TOKEN,src=.env` if you prefer; adjust Dockerfile if you go that route.

## Build (do **not** run inside OpenClaw)

```bash
docker compose build \
  --build-arg CUDA_VERSION=13.1.0 \
  --build-arg HF_TOKEN=$(grep HF_TOKEN .env | cut -d'=' -f2)
```

This will:
- Install llama.cpp + vLLM
- Download both Hugging Face repos into `/opt/models`
- Convert Llama 3.1 to `Meta-Llama-3.1-8B-Instruct-Q4_K_M.gguf`

## Run

```bash
docker compose up -d
```

Ports exposed:
- `8080` → llama.cpp HTTP server (main model)
- `8000` → vLLM OpenAI-compatible endpoint (fallback)

## Verification commands

Once the stack is up, use the following quick checks:

```bash
# 1. Llama.cpp streaming completion (primary model)
curl -s http://localhost:8080/completion \
  -H "Content-Type: application/json" \
  -d '{"prompt":"You are an assistant. Say hello in German.","stream":false,"n_predict":64}'

# 2. vLLM OpenAI-compatible chat completion (fallback model)
curl -s http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer test-key" \
  -d '{
        "model": "phi-3.5-mini",
        "messages": [
          {"role": "system", "content": "Be concise."},
          {"role": "user", "content": "Summarize the purpose of this server in German."}
        ],
        "max_tokens": 128
      }'
```

A valid JSON response from each endpoint confirms both runtimes and models are wired correctly.

## Updating models

If you need to refresh the weights later, rebuild the image (the `download_models.sh` script always downloads from HF).

## Troubleshooting

- **HF token errors**: ensure the token is valid and has accepted Meta Llama 3.1 T&Cs.
- **CUDA mismatches**: the container expects the host driver to support CUDA 13.1; `nvidia-smi` should work on the host.
- **Slow conversions**: the GGUF conversion can take several minutes and tens of GB disk while building. Keep at least 50 GB free.
