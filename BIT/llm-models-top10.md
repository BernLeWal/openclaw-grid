# Top 10 local-model candidates (best fit first)
Each entry lists why it helps as an OpenClaw agent, the optimal setup for your 11 GB VRAM/German+English requirement, and the quantitative expectations.

1. **Meta Llama 3.1 8B Instruct** - USE
    - Why: Native multilingual (includes German), tool calling support, 128k context for long agent traces (Source: https://huggingface.co/meta-llama/Llama-3.1-8B-Instruct).
    - Optimized setup: GGUF Q4_K_M or Q5_K_M via llama.cpp/vLLM in Docker; needs ~9–10 GB VRAM at 32k context (Source: hardware-corner link).
    - Expected perf: ≈60 tok/s on RTX 2080 Ti when quantized (TechReviewer Qwen3 8B figure as proxy), keeping you under 60 s for ~3.5k-token replies.
    - Agent note: Strong tool-use formatting out of the box, so minimal system prompt gymnastics needed.

2. **Qwen 2.5 7B Instruct** - CANDIDATE
    - Why: 131k context via YaRN, excels at structured outputs/JSON—handy for skill invocations (Source: https://huggingface.co/Qwen/Qwen2.5-7B-Instruct).
    - Optimized setup: vLLM with QLoRA/Q4_K_M; VRAM ≈8–9 GB @32k context; keep rope scaling disabled unless you truly need >32k to avoid short-context regression (Source: same page + hardware-corner).
    - Expected perf: Same 58–70 tok/s class as above; handles German thanks to 29-language training.
    - Agent note: Qwen configs expose function signatures; pairs nicely with OpenClaw tool schemas.


3. **DeepSeek-R1-Distill-Qwen-7B** - CANDIDATE
    - Why: Reasoning-focused distilled CoT model; better self-checking before executing commands (Source: https://huggingface.co/deepseek-ai/DeepSeek-R1-Distill-Qwen-7B).
    - Optimized setup: Run the Qwen tokenizer/template but quantize to Q4_K_M; inherits the 128k context from Qwen2.5.
    - Expected perf: Slightly slower (~50 tok/s) because of heavier CoT outputs, but still inside 120 s even for 1k-token generations; VRAM same as Qwen 7B.
    - Agent note: Good for tasks needing critique/reason-before-act, reducing hallucinated shell commands.


4. **Mistral 7B Instruct v0.3** - CANDIDATE
    - Why: Fast decoding, 32,768-token context, mature function-calling tokens (Source: https://lmstudio.ai/models/mistralai/mistral-7b-instruct-v0.3).
    - Optimized setup: Use mistral_inference or llama.cpp Q4_K_S; expect 7–8 GB VRAM usage at 16k context.
    - Expected perf: Slightly above 70 tok/s on Ampere cards; TechReviewer’s VRAM class data implies ~55 tok/s on 2080 Ti, still sub-minute responses.
    - Agent note: Lightweight safety layer; add your own guardrails in system prompt.

5. **Gemma 2 9B IT** - CANDIDATE
    - Why: Google’s 9B excels at instruction following; 8k context but strong math/coding (Source: https://huggingface.co/google/gemma-2-9b-it + https://www.generativeaipub.com/p/google-releases-gemma-2-a-lightweight).
    - Optimized setup: BitsAndBytes 4-bit in transformers; VRAM ≈9 GB for weights + 0.5 GB per extra 1k tokens, so stay near 6–7k contexts.
    - Expected perf: 45–55 tok/s on 2080 Ti due to larger hidden size; still inside 120 s for 2–3 paragraph replies.
    - Agent note: Great for code-heavy tasks (HumanEval 72+) but needs German-specific validation since training is English-first.


6. **Yi 1.5 9B Chat (16k variant)** - SKIPPED (no chinese lang)
    - Why: Balanced bilingual ability (Chinese + English/German) and 4k/16k/32k context SKUs (Source: https://huggingface.co/01-ai/Yi-1.5-9B-Chat).
    - Optimized setup: Prefer the 16k checkpoint; Q4_K_M fits ~10 GB VRAM.
    - Expected perf: ~45 tok/s; benefits from long-context RAG interplay because of strong reading comprehension benchmarks.
    - Agent note: More verbose style; tighten temperature for deterministic file edits.


7. **Phi‑3.5 Mini Instruct (3.8B)** - USE
    - Why: Tiny yet high-quality reasoning, 128k context, multilingual (Source: https://huggingface.co/microsoft/Phi-3.5-mini-instruct).
    - Optimized setup: Run pure FP16 in vLLM (still <6 GB VRAM) to save quantization time.
    - Expected perf: 90–110 tok/s on 2080 Ti because of small size; ideal fallback when GPU is partially loaded.
    - Agent note: Great for tool orchestration prototypes; guard against hallucinations on long factual requests.

8. **MiniCPM3‑4B** - SKIPPED (no chinese)
    - Why: 32k context, benchmark average beats many 7B models, supports function calling (Source: https://huggingface.co/openbmb/MiniCPM3-4B).
    - Optimized setup: bfloat16 via transformers (≈5 GB VRAM) or 4-bit to drop to ≈3 GB; run two instances for multi-agent experiments.
    - Expected perf: 100+ tok/s, so near-interactive latency even with 1k outputs.
    - Agent note: Chinese-first but English (and decent German) available; verify tone before posting externally.


9. **Aya 23 8B (Cohere)** - SKIPPED
    - Why: Tuned for 23 languages (explicitly German), 8k context, strong multilingual benchmarks (Source: https://huggingface.co/CohereLabs/aya-23-8B).
    - Optimized setup: BF16 → quantize to 4-bit for ~9 GB VRAM.
    - Expected perf: 55–65 tok/s; watch license (CC-BY-NC + Acceptable Use) if you automate commercial workflows.
    - Agent note: Excellent for translating human instructions into German responses while keeping context.


10. **GLM‑4‑9B Chat** - SKIPPED
    - Why: 128k context, built-in tool calling & long-context RAG, multilingual (26 languages) (Source: https://huggingface.co/zai-org/glm-4-9b-chat).
    - Optimized setup: Run GLM’s transformers backend with BF16 + AWQ int4 to squeeze under 11 GB; may need small CPU KV cache for >64k tokens.
    - Expected perf: 40–50 tok/s; still within 120 s for long answers if you stream outputs to the chat surface.
    - Agent note: Ships function-calling benchmark parity with GPT-4 turbo (Berkeley leaderboards), so good for structured tooling runs.

## Research recap (scope & constraints)

* Followed OpenClaw’s own guidance that local agents stay safe only when you keep as much context and quality as possible and avoid over-quantizing “toy” checkpoints (Source: https://docs.openclaw.ai/gateway/local-models).
* Benchmarked feasibility for your RTX 2080 Ti: TechReviewer’s measurements show ~58–72 tok/s on Qwen3 8B Q4 and only ~19–23 tok/s once you spill into 20B models, so 7–9B in high-quality 4-bit fits your 60‑120 s latency target best (Source: https://www.techreviewer.com/tech-specs/nvidia-rtx-2080-ti-gpu-for-llms/).
* Cross-checked VRAM envelopes with Hardware Corner’s llama.cpp measurements (Qwen3 8B Q4 ≈9–11 GB at 32k tokens), confirming you must stay at or below ~9B parameters unless you tolerate CPU offload (Source: https://www.hardware-corner.net/llm-vram-usage-compared/).
* Performance references (tokens/s vs. GPUs) pulled from Geerling’s llama.cpp benchmarks to show how 2080 Ti compares with newer cards when sizing throughput margins (Source: https://github.com/geerlingguy/ai-benchmarks/blob/main/README.md).