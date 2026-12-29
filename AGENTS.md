# AGENTS.md — qwen4 filibustero cyber-red recipe

Top-to-bottom setup for agents working with this recipe on an NVIDIA DGX Spark
(GB10, `sm_121`). Run every command from the recipe root
(`~/.runners/qwen4-35b-a3b-filibustero-cyber-red` on bab). The recipe serves
`dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` via TensorFold (`flashnext`)
with DFlash2 drafting; looped recurrent depth is opt-in (`LOOP_PASSES=3`, `T=3`) and defaults to stock `T=1`.

## 1. Prerequisites

- NVIDIA DGX Spark (GB10, `sm_121`), NVIDIA Container Toolkit (`docker --gpus all`),
  CUDA 13.0+ driver, `curl`, Python 3.
- Hugging Face CLI (`hf` or `huggingface-cli`) and auth for the gated model repo
  `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` (`hf auth login`).
- `HF_CACHE` defaults to `~/.cache/huggingface` and is mounted read-only into the
  container as `/huggingface`. Model weights, DFlash2 drafter, and loop sidecar
  adapters must all live under this cache.
- Check what is already present before downloading anything:
  ```bash
  docker image inspect tensorfold:source >/dev/null 2>&1 && echo "image ok" || echo "need build"
  ls ~/.cache/huggingface/hub/models--dakeldani--qwen4-35b-a3b-filibustero-cyber-red-FP8/snapshots 2>/dev/null
  ls ~/.cache/huggingface/hub/models--RadixArk--Qwen4-35B-A3B-Dflash2/snapshots 2>/dev/null
  ls ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/{default_t2,default_t3} 2>/dev/null
  ```

## 2. Build the Container Image

```bash
./scripts/rebuild.sh          # First run: full Docker build of tensorfold:source
./scripts/rebuild.sh --full   # Force a clean full build
```

Incremental rebuilds after CUDA/Zig edits (see `scripts/rebuild.sh`):
```bash
./scripts/rebuild.sh                  # Recompile Zig binary + repackage tensorfold:source
./scripts/rebuild.sh qmmf fp8_experts # Recompile specific .cu fatbins + rebuild
```

Confirm `docker image inspect tensorfold:source` succeeds before starting.

## 3. Download Model Weights and DFlash2 Drafter

`./start.sh` auto-downloads missing repos, but pre-downloading is faster and
explicit:

```bash
HF_HUB_DISABLE_XET=1 hf download dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8 --max-workers 4
HF_HUB_DISABLE_XET=1 hf download RadixArk/Qwen4-35B-A3B-Dflash2 --max-workers 4
```

The FP8 repo keeps `config.json` and serving weights at the repository root.

## 4. Download Pinned Looped Sidecar Adapters (Opt-in)

`LOOP_PASSES=3` is opt-in; when opting in, the v2.2 sidecar adapters must be
present before first boot. Pin to `sliderforthewin/Looped-Qwen4-35B-A3B` commit
`1574631bdf25566d969a65292cc41234da4228c8` (v2.2; the HF repo has no tags):

```bash
mkdir -p ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/{default_t2,default_t3}
for t in 2 3; do
  curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.json" \
    -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.json
  curl -fsSL "https://huggingface.co/sliderforthewin/Looped-Qwen4-35B-A3B/resolve/1574631bdf25566d969a65292cc41234da4228c8/mlx/default_t${t}/loop_adapter_mlx.safetensors" \
    -o ~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t${t}/loop_adapter_mlx.safetensors
done
```

Verify the v2.2 bundle:
- `default_t3`: 24,515,568 B safetensors, JSON `num_passes: 3`, `gate_lora_rank: 0`,
  source `sha256: 48a982575a45f3da3a5afb3845418cf8ba154d68e696b377ee6262486d498d66`.
- `default_t2`: 23,891,136 B safetensors, JSON `num_passes: 2`, `gate_lora_rank: 0`.
- `start.sh` resolves `TF_FLASHNEXT_LOOP_DIR=/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t3`
  for `LOOP_PASSES=3` and passes `TF_FLASHNEXT_LOOP_PASSES=3`.

Do not point the URLs back at `resolve/main`; it floats. Bump the commit pin
only deliberately and re-check the loader format (54 tensors, rank 128,
`delta_rms_match: true`, `*_tanh` keys) in
`TensorFold/zig/src/families/flashnext/cuda_loop.zig`.

## 5. Configure

Defaults live in `scripts/config.sh`; override via environment or a local `.env`
(copy `.env.example`). Key defaults:

| Variable | Default | Notes |
|---|---|---|
| `MODEL_ID` / `SERVED_NAME` | `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` / `Qwen4-35B-A3B-filibustero-CYBER-RED` | Gated FP8 repo; serving weights at root |
| `HOST` / `PORT` | `0.0.0.0` / `8888` | OpenAI-compatible endpoint |
| `CONTEXT` / `PARALLEL` / `KV_DTYPE` | `1048576` / `16` / `fp8` | 1M ctx, 16 streams |
| `LOOP_PASSES` | `1` | Stock T=1 (40 layers); opt in with `3` (T=3, 72 effective layers) |
| `LOOP_CD_OMEGA` / `LOOP_DIR` | unset | Optional LoopCD-Hidden / custom adapter dir |
| `DFLASH` / `DFLASH_MODEL` | `1` / `RadixArk/Qwen4-35B-A3B-Dflash2` | `DFLASH=0` uses built-in MTP |
| `THINKING` / `THINKING_BUDGET` / `THINKING_RESERVE` | `1` / `0` / `0` | Unlimited thinking by default |
| `LOOP_GUARD` / `TOOL_THINK_CLOSE` | `1` / `1` | Repetition-loop guard, tool-call thinking close |
| `WAIT_TIMEOUT` | `1800` | First boot wait for `/v1/models` (cold FP8 load can exceed 10 min) |

## 6. Preflight Dry Run

```bash
bash -n start.sh scripts/config.sh scripts/banner.sh
DRY_RUN=1 ./start.sh
```

Expected in the printed docker command (default T=1): no `TF_FLASHNEXT_LOOP_*` env.

Opt-in T=3 check — must print `-e TF_FLASHNEXT_LOOP_DIR=/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t3` and `-e TF_FLASHNEXT_LOOP_PASSES=3`:
```bash
LOOP_PASSES=3 DRY_RUN=1 ./start.sh
```

## 7. Start, Stop, and Query

```bash
./start.sh              # Start container qwen4-35b-a3b-fp8 on 0.0.0.0:8888
./start.sh restart      # Stop + restart with current config/.env
./stop.sh               # Stop and remove container
```

Verify:
```bash
curl -s http://127.0.0.1:8888/health
curl -s http://127.0.0.1:8888/v1/models
docker logs qwen4-35b-a3b-fp8 2>&1 | grep "loaded looped adapter"
# expect: loaded looped adapter from .../default_t3 (T=3, core=L12..27, rank=128, ...)
```

Chat smoke test:
```bash
curl http://127.0.0.1:8888/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"Qwen4-35B-A3B-filibustero-CYBER-RED","messages":[{"role":"user","content":"hello"}],"max_tokens":64}'
```

If this recipe is deployed as a sidecar lane (e.g. on bab), stop it before any
primary/gateway restart that requires the sidecar down.

## 8. Quality and Benchmarks

```bash
python3 scripts/quality_check.py      # 7-task executable gate (expect 7/7 PASS)
python3 scripts/bench.py              # decode/prefill/concurrency/MTP suite
python3 scripts/hard_quality_eval.py  # 21-task hard eval
```

## 9. Working Rules for Agents

- Report differences and suggested changes first; apply only after the user says so.
- Config edits and deploys/restarts are separate steps: edit files, do not
  start/restart/deploy unless asked.
- Keep docs, CHANGELOG.md, and the version header in step with behavior changes.
- Never edit vendored `TensorFold/` unless the task is explicitly a kernel/engine
  change; rebuild via `./scripts/rebuild.sh` after any `TensorFold/` edit.
