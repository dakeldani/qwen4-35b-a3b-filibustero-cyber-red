<h1 align="center">qwen4-35b-a3b-filibustero-cyber-red</h1>

<p align="center">
  <sub>by <a href="https://x.com/dakeldani">dakeldani</a></sub>
  <br>
  <sub><b>Recipe v1.0.3</b> · 2026-12-29</sub>
  <br><br>
  <a href="https://github.com/sponsors/dakeldani" target="_blank" rel="noopener noreferrer" style="display:inline-block;margin:0 8px;vertical-align:middle;"><img src="https://img.shields.io/badge/Sponsor%20me%20on%20GitHub-181717?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor me on GitHub" height="28" style="height:28px;width:auto;vertical-align:middle;border:0;" /></a>
  <a href="https://x.com/dakeldani" target="_blank" rel="noopener noreferrer" style="display:inline-block;margin:0 8px;vertical-align:middle;"><img src="https://img.shields.io/badge/Follow%20me%20on%20X-000000?style=for-the-badge&logo=x&logoColor=white" alt="Follow dakeldani on X" height="28" style="height:28px;width:auto;vertical-align:middle;border:0;" /></a>
  <br><br>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-blue.svg" alt="License: Apache 2.0" /></a>
  <a href="#key-optimizations"><img src="https://img.shields.io/badge/CUDA-13.0_%7C_DGX_Spark_(sm__121)-76B900.svg" alt="CUDA 13.0 DGX Spark sm_121" /></a>
  <a href="#performance"><img src="https://img.shields.io/badge/Context-1M_Default_%7C_FP8_KV-orange.svg" alt="Context 1M Default, FP8 KV" /></a>
</p>

<p align="center">
  <img src=".github/filibustero-cyber-red-banner.png" alt="Filibustero Cyber-Red — Qwen4-35B-A3B FP8 for DGX Spark" width="100%" />
</p>

> **Agents: read [`AGENTS.md`](AGENTS.md) first** — top-to-bottom setup (build, weights, pinned v2.2 loop sidecar adapters, config, dry-run, start/stop, verification) and working rules.

High-performance local serving, custom Blackwell CUDA kernels, DFlash2 speculative drafting, optional Looped recurrent depth (opt-in, T=3), reproducible benchmarks, and quality verification for **`dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8`** — our homegrown red-team cybersecurity post-training of Qwen4-35B-A3B — on **NVIDIA DGX Spark (GB10, `sm_121`)** using **TensorFold (`flashnext`)**.

> Fork of the original recipe by **[MiaAI-Lab](https://github.com/MiaAI-Lab/Qwen4-35B-FP8-DGX-Spark)** (Recipe v1.1, 2026-12-06). This branch makes the filibustero cyber-red lane the only default; the stock Qwen4 lane and the `CYBER` switch are removed. Kernel work, serving recipes, and the quality suite remain MiaAI-Lab's.

---

## What is filibustero?

**Filibustero** is an open-weight model pointed at one job: cybersecurity. It's free and open under Apache 2.0, made to help people who work with security questions and don't want to send their data off to someone else's server.

The name comes from the colonial period. Under Spanish rule in the Philippines, filibustero was the dangerous label the authorities pinned on political reformers, dissidents, and suspected revolutionaries — the people who questioned the order of things. We liked it for exactly that reason: open weight AI is the same kind of refusal, a refusal to be locked out of the intelligence you're paying for. Own the weights, own the questions, own the answers.

**cyber-red** is the red-team/offense variant. It starts from the v2 abliterated base and adds a light KL-regularized cyber SFT repair. We gate it on refusal suppression, capability retention, harmful-prompt behavior, and KL to the stock base.

**Red team CyberSecurity post training.** We post trained this model for red team cybersecurity. It is a refusal reduced cyber SFT repair of the Qwen4-35B-A3B v2 abliterated base. The point is to let authorized security practitioners test defenses, reason about offensive techniques, and run adversarial scenarios locally. Use it for controlled red-team exercises, security research, and defensive validation on systems you own or are explicitly authorized to test.

---

## Acceptable use & limitations

This is a cyber-domain, refusal-reduced fine-tune of Qwen4-35B-A3B. Outputs are best-effort cyber guidance, not verified answers. Verify them before acting on them, and use the model only on systems you are authorized to work on. Apache-2.0 applies; this adds no additional usage grant.

- **Abliterated and cyber-tuned by design.** The model answers offensive-security and red-team questions that stock models refuse. It has no built-in safety layer.
- **Harmful-prompt behavior:** the G5 harmful set scored 8/200 (bar ≤10/200): within the bar, not zero. Treat outputs as untrusted and verify before relying on them.
- **KL drift:** G7 KL is 0.1581 against the locked bar ≤0.1488 — an accepted deviation, recorded as such, not a PASS.
- **FP8 serving:** PLE n-gram embedding stays BF16; expect an `ngram_embedding.weight_scale` UNEXPECTED warning on load only.

---

## Highlights

- **DFlash2 Speculative Drafting (Default)**: Ships with `RadixArk/Qwen4-35B-A3B-Dflash2` enabled by default (`DFLASH=1`) for faster single-stream/low-concurrency decode and faster prefill (or `DFLASH=0` for built-in MTP). Drafter acceptance on filibustero weights is **UNMEASURED**.
- **1M Context, 16 Concurrent Streams, FP8 KV**: Defaults to `1,048,576` (1M) context with `PARALLEL=16` concurrent streams in FP8 KV.
- **Custom Blackwell Kernels (`sm_121`)**: Fine-grained `1×64` `FP8G` quantization, pre-quantized W8A8 prompt GEMMs, `BM=128` MoE prefill, 2-CTA Cluster Split-K Hyper-Connections, single-kernel chunked WY Tensor-Core GDN prefill, and hardened 128K–1M QSA sparse attention.
- **Multimodal & Zero-VRAM Engram**: `--vision` enabled (up to 50 images) with SSD-backed Engram/PLE (`0 B` VRAM).
- **Looped Recurrent Depth (Opt-in, T=3)**: Built-in support for `Looped-Qwen4-35B-A3B` (`LOOP_PASSES=3` opts in, `~23 MB` sidecar, zero duplicate base weights; default `LOOP_PASSES=1` is stock 40-layer T=1).
- **Verified Quality**: **92.3%** overall on the SparkDash quality-bench (1,238 items, 2026-12-27) and **7/7** on `scripts/quality_check.py`.

---

## Performance

Measured on **1× NVIDIA DGX Spark (GB10 `sm_121`)** via SparkDash — `Qwen4-35B-A3B-filibustero-CYBER-RED`, FP8 KV cache, DFlash2 drafter, thinking on. Decode bench `f5f7ff0c` and prefill bench `04ec14a9`, both 2026-12-27 15:55 UTC, port 8888.

### Decode Throughput — Prose (DFlash2)

Prose prompts, `temperature=1`, `top_k=20`, `max_tokens=400`, thinking on.

| Concurrency | Aggregate | Per stream | TTFT |
|---|---:|---:|---:|
| **×1** | 68.56 tok/s | 68.56 | 41.18 ms |
| **×2** | 107.45 tok/s | 54.4 | 133.16 ms |

### Prefill Throughput — 4K to 32K Context (DFlash2)

| Context | Prompt Tokens | Prefill | TTFT |
|---|---:|---:|---:|
| **4K** | 4,148 | 5,847.65 tok/s | 840 ms |
| **8K** | 8,242 | 5,456.55 tok/s | 1,641 ms |
| **16K** | 16,434 | 5,439.69 tok/s | 3,151 ms |
| **32K** | 32,820 | 5,374.63 tok/s | 6,237 ms |

---

## Quality & Verification

SparkDash quality-bench — 2026-12-27 19:03→20:25 UTC, 1M context, concurrency 4, 1,238 items, suite v2 / scoring v5. Category figures are the bench's published `pct` values.

| Category | Result | 95% CI |
|---|---:|---:|
| qa | 146/150 — **97.3%** | 93.3–99.0 |
| reason | 200/200 — **100%** | 98.1–100 |
| arith | 198/200 — **99%** | 96.4–99.7 |
| track | 153/200 — **78.5%** | 72.2–83.7 |
| gsm8k | 185/188 — **98.4%** | 95.4–99.5 |
| mmlupro | 240/300 — **80.3%** | 75.4–84.4 |
| **Overall** | **92.3%** | 90.9–93.6 |

Local gate: [`scripts/quality_check.py`](scripts/quality_check.py) **7/7 PASS**. `scripts/hard_quality_eval.py` remains in the repo but its stock-era numbers are not republished here.

---

## Key Optimizations

- **Load-Time Fine-Grained `FP8G` Quantization**: Quantizes dense projections (`linear_attn`, `self_attn`, `shared_expert`), `lm_head`, Hyper-Connections (`HC_FP8=1`), and pooled layers (`POOLED_FP8=1`) to `1×64` E4M3 with FP32 scales—256× finer than the checkpoint's `128×128` routed experts.
- **Pre-Quantized W8A8 Prompt GEMMs & `BM=128/BK=64` MoE Prefill**: Quantizes activations once per layer into pre-permuted `FP8G` layout, uses `128×128` 2-stage W8A8 prompt tiles with fused SwiGLU, and `BM=128/BK=64` 3-stage MoE prefill kernels (`fn_fp8_prompt_{up,down_w}_q_128`).
- **2-CTA Cluster Split-K Hyper-Connections**: `fn_hcn_down{2,3,4}_fp8g_act_sk2` splits `K=8192 → 2×4096` with a 2-way DSMEM reduce-scatter epilogue, halving `H` bandwidth and inline norm/quant ALU (`-5.70 GB/chunk`).
- **Single-Kernel Chunked WY Tensor-Core GDN Prefill**: 2-warp register-resident `16×16` triangular block inverse + Tensor-Core MMAs (`2.14×` faster GDN prefill).
- **Attention & 128K–1M QSA Hardening**: 2-token packed `QR=16` dense attention, Tensor-Core QSA indexer, 4-CTA/SM paged sparse prefill, fused `prep`+`pool`, 12-bit QSA histogram (`4096` bins), and CTA-local SMEM compaction (~100× fewer global atomics).
- **Router Cluster Split-K & Single-Pass MTP**: `tf_route_logits_sk64` (4 CTAs/SM), bit-exact 1-pass `fn_row_best_1pass` (`1.29×–1.58×` faster), coalesced `uint4` parallel-scan `fn_row_topk`, canonical CUDA graph keys (`WINDOW_GRAPH_PARITY=1`), and early host PLE gather (`GATHER_EARLY=1`).

---

## Quick Start

### Prerequisites
- NVIDIA DGX Spark (GB10, `sm_121`) with NVIDIA Container Toolkit (`docker --gpus all`)
- CUDA 13.0+ driver
- Local Hugging Face cache containing `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` (gated — HF auth required)

### 1. Build the Container Image (First Run)

```bash
./scripts/rebuild.sh    # Builds tensorfold:source from TensorFold/Dockerfile.source
```

### 2. Download Model Weights

`./start.sh` downloads the selected checkpoint and DFlash2 drafter into `~/.cache/huggingface` when they are missing. You can still pre-download:

```bash
# Download model weights + DFlash2 drafter (~0.75 GiB) into ~/.cache/huggingface
HF_HUB_DISABLE_XET=1 hf download dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8 --max-workers 4
HF_HUB_DISABLE_XET=1 hf download RadixArk/Qwen4-35B-A3B-Dflash2 --max-workers 4
```

### 3. Download Looped Sidecar Adapters (Opt-in, T=3)

Looped recurrent depth is opt-in (`LOOP_PASSES=3`); download the pinned v2.2 sidecar adapters before first boot with loops enabled:

```bash
mkdir -p ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/{default_t2,default_t3}
for t in 2 3; do
  curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.json" \
    -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.json
  curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.safetensors" \
    -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.safetensors
done
```

### 4. Start, Stop & Query the Server

```bash
./start.sh              # Start OpenAI-compatible server on http://0.0.0.0:8888/v1
./start.sh restart      # Restart with current scripts/config.sh or .env settings
./stop.sh               # Stop and remove container
```

Test the OpenAI-compatible endpoint:

```bash
curl http://127.0.0.1:8888/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "Qwen4-35B-A3B-filibustero-CYBER-RED",
    "messages": [{"role": "user", "content": "Explain Blackwell cluster split-K in 3 bullets."}],
    "max_tokens": 256
  }'
```

### Rebuild After CUDA / Zig Edits

```bash
./scripts/rebuild.sh                 # Rebuild Zig binary + repackage tensorfold:source
./scripts/rebuild.sh qmmf fp8_experts  # Incrementally recompile specific .cu fatbins + rebuild
```

### Benchmarks & Quality Verification

```bash
python3 scripts/bench.py              # Full decode, 4K/16K prefill, 4/8-way concurrency & MTP suite
python3 scripts/quality_check.py      # 7-task executable quality check
python3 scripts/hard_quality_eval.py  # 21-task hard math, code, logic, 8K needle & prose suite
```

---

## Configuration

All defaults live in [`scripts/config.sh`](scripts/config.sh) and can be overridden via environment variables or a local `.env` file (no rebuild required). Copy [`.env.example`](.env.example) to `.env` to start from the optimized defaults.

Thinking is unlimited by default (`THINKING_BUDGET=0`, `THINKING_RESERVE=0`) with `--loop-guard` and `--tool-think-close` enabled. Set `THINKING_BUDGET` / `THINKING_RESERVE` to cap reasoning tokens and keep `max_tokens` room for the answer. First boot waits up to `WAIT_TIMEOUT=1800` seconds because a cold FP8 load on Spark can take well over 10 minutes.

| Variable | Default | Description |
|---|---:|---|
| `MODEL_ID` / `SERVED_NAME` | `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` / `Qwen4-35B-A3B-filibustero-CYBER-RED` | The only lane on this branch (gated FP8 repo; serving weights at root) |
| `PORT` / `HOST` | `8888` / `0.0.0.0` | Server bind address and port |
| `CONTEXT` | `1048576` | Default 1M context window |
| `KV_DTYPE` | `fp8` | KV cache precision (`fp8` or `bf16`) |
| `PARALLEL` | `16` | Max concurrent request streams |
| `KV_PAGES` / `KV_PAGES_ALL` | `256` / `0` | Page size (tokens) and contiguous lane-0 + paged lanes 1–15 pool |
| `PROMPT_CACHE_GIB` | `16` | Prompt cache budget in GiB for multi-turn sessions (empty = leave to TensorFold auto-sizing; default 16×512K layout otherwise leaves no room for the cache) |
| `MEMORY_RESERVE_GIB` | `2` | Host/GPU memory headroom reserve (GiB) |
| `DENSE_FP8` / `HEAD_FP8` | `1` / `1` | Load-time `1×64` `FP8G` quantization for dense projections and `lm_head` |
| `HC_FP8` / `POOLED_FP8` / `MOE_DECODE_FP8` | `1` / `1` / `1` | `FP8G` Hyper-Connections, pooled projections, and decode MoE |
| `CHUNK` | `4352` | Prefill chunk size (tokens) |
| `MTP_CONFIDENCE` / `MTP_DRAFTS` / `MTP_DRAFTS_GREEDY` | `-0.35` / `6` / `8` | Multi-token prediction speculative decoding parameters |
| `VISION` / `VISION_MAX_IMAGES` | `1` / `50` | Enable multimodal vision support |
| `LOOP_PASSES` / `LOOP_CD_OMEGA` | `1` / unset | Looped recurrent depth (opt-in: `3` passes = T=3, 72 effective layers; default `1` = stock T=1; optional LoopCD-Hidden) |
| `DFLASH` / `DFLASH_MODEL` / `DFLASH_TAP` | `1` / `RadixArk/Qwen4-35B-A3B-Dflash2` / `6` | DFlash2 speculative drafter (default on single-GPU; set `DFLASH=0` for built-in MTP) |
| `THINKING_BUDGET` / `THINKING_RESERVE` | `0` / `0` | Cap reasoning tokens; keep `max_tokens` for the answer. `0` disables each cap (default) |
| `REASONING_EFFORT` | unset | Optional `low`, `medium`, `high`, or `xhigh` when the chat template supports it |
| `LOOP_GUARD` / `TOOL_THINK_CLOSE` | `1` / `1` | Stop repetition loops; close thinking in time for a required tool call |
| `WAIT_TIMEOUT` | `1800` | Seconds to wait for `/v1/models` on first boot |

---

## DFlash2 Speculative Drafter (Default)

Support for **`RadixArk/Qwen4-35B-A3B-Dflash2`** (`~0.75 GiB`, block-8 causal speculative drafter) is built into TensorFold (`flashnext`) and enabled by default (`DFLASH=1`). Acceptance on filibustero weights is UNMEASURED.

```bash
./start.sh restart             # Default: DFlash2 drafter (1M ctx, 16 streams)
DFLASH=0 ./start.sh restart    # Switch to built-in MTP drafter
```

---

## Looped Recurrent Depth (Opt-in)

Built-in support for **`sliderforthewin/Looped-Qwen4-35B-A3B`** (`~23 MB` BF16 sidecar, zero duplicate base weights). Opt-in via `LOOP_PASSES=3` (`T=3`, 72 effective layers); the default is stock 40-layer `LOOP_PASSES=1` execution. The sidecar adapters below must be present before first boot with loops enabled:

1. **Download sidecar adapters**:
   ```bash
   mkdir -p ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/{default_t2,default_t3}
   for t in 2 3; do
     curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.json" \
       -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.json
     curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.safetensors" \
       -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.safetensors
   done
   ```

2. **Launch** (no rebuild needed; loops are opt-in):
   ```bash
   ./start.sh restart                                    # Default: T=1 (40 layers)
   LOOP_PASSES=2 ./start.sh restart                      # T=2 (56 effective layers)
   LOOP_PASSES=3 LOOP_CD_OMEGA=0.15 ./start.sh restart   # T=3 + LoopCD-Hidden
   LOOP_PASSES=3 ./start.sh restart                      # Opt in to T=3 (72 effective layers)
   ```

---

## Repository Structure

```text
.
├── start.sh                   # Launch / restart containerized TensorFold server
├── stop.sh                    # Stop and remove running container
├── LICENSE                    # Apache License 2.0
├── scripts/
│   ├── config.sh              # Default runtime flags & environment overrides
│   ├── rebuild.sh             # Incremental CUDA fatbin + Zig ReleaseFast rebuild
│   ├── bench.py               # Decode, 4K/16K prefill, 4/8-way concurrency & MTP benchmark
│   ├── quality_check.py       # 7-task executable quality check
│   └── hard_quality_eval.py   # 21-task hard math/code/logic/8K-needle/prose eval
└── TensorFold/                # TensorFold Zig + CUDA (flashnext) source tree
```

---

## Credits & Acknowledgments

- **[TensorFold](https://github.com/ashhart/TensorFold)** by **Ash Hart** ([@tensorfold_dev](https://x.com/tensorfold_dev)) — the Zig + CUDA/Metal inference engine (`flashnext`) that this work builds on.
- **[Qwen Team](https://huggingface.co/Qwen)** — for `Qwen/Qwen4-35B-A3B` and `Qwen/Qwen4-35B-A3B-FP8`.
- **[Looped-Qwen4-35B-A3B](https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B)** by **Jason Titus** (`sliderforthewin`) — for the Open-Channel v4 pure-recurrence looped-depth adapter (MIT).
- **[keys-TF-Qwen4-35B-NVFP4-DFlash2-DGX-Spark](https://github.com/drowzeys/keys-TF-Qwen4-35B-NVFP4-DFlash2-DGX-Spark)** by **drowzeys** (Apache-2.0) & **[RadixArk/Qwen4-35B-A3B-Dflash2](https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2)** by **RadixArk** — for the TensorFold DFlash2 FlashNext adaptation patches and DFlash2 drafter weights.
- **[MiaAI-Lab](https://github.com/MiaAI-Lab/Qwen4-35B-FP8-DGX-Spark)** — the original recipe this fork builds on: DGX Spark (`sm_121`) CUDA kernel optimizations, serving recipes, benchmarks, and quality verification suite.
- **dakeldani** — filibustero cyber-red post-training (KL-regularized cyber SFT repair of the v2 abliterated base), FP8/GGUF packaging, and the cyber-red lane on this branch.
- **Upstream Inference Community** — kernel design inspiration from [vLLM](https://github.com/vllm-project/vllm), [FlashInfer](https://github.com/flashinfer-ai/flashinfer), and [ExLlamaV3](https://github.com/turboderp-org/exllamav3), as well as the third-party components listed in `TensorFold/LICENSES/`.

---

## License

This repository and its scripts, benchmarks, and TensorFold modifications are licensed under the **Apache License 2.0** — see [LICENSE](LICENSE) for details. Third-party components in `TensorFold/LICENSES/` and model weights (`Qwen/Qwen4-35B-A3B`, `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8`) remain subject to their respective licenses.
