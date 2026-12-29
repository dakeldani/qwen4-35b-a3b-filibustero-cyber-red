# Changelog — qwen4-filibusterismo

## v1.0.3 - 2026-12-29 — looped recurrent depth is opt-in; default back to T=1

Branch `feature/loop-passes-1-only` (base `f380d0a`, v1.0.2).

- `scripts/config.sh`: `LOOP_PASSES` defaults to `1` (stock 40-layer T=1, no
  loop env passed). Set `LOOP_PASSES=2` or `3` to opt in to looped recurrent
  depth (56 / 72 effective layers). The v2.2 sidecar adapters are only needed
  when opting in.
- `.env.example`: `LOOP_PASSES=1` aligned with `config.sh`.
- `README.md`: version header bumped to v1.0.3; looped recurrent depth
  documented as opt-in throughout (intro, highlights, config table, Quick
  Start step 3, Looped section and launch examples).
- `AGENTS.md`: defaults table, preflight dry-run expectations, and the sidecar
  adapter section aligned with the T=1 default.
- Verification: `bash -n` clean on the recipe scripts; `DRY_RUN=1 ./start.sh`
  (default) prints no `TF_FLASHNEXT_LOOP_*` env; `LOOP_PASSES=3 DRY_RUN=1
  ./start.sh` prints `TF_FLASHNEXT_LOOP_DIR=…/default_t3` and
  `TF_FLASHNEXT_LOOP_PASSES=3`; `LOOP_PASSES=3` live boot loads
  `default_t3 (T=3, core=L12..27, rank=128)`. Tool-loop probe batteries at
  T=1 and T=3 (direct API + gateway, temps 0.0–1.0, thinking on/off, held
  `tool_choice=required`, garbage/partial tool results, efforts low/xhigh/none)
  terminate except an explicit "retry until success" prompt against an
  always-failing tool, which loops at both settings.

## v1.0.2 - 2026-12-28 — MODEL_ID points to the dedicated cyber-red FP8 repo

- `scripts/config.sh`: `MODEL_ID` defaults to
  `dakeldani/qwen4-35b-a3b-filibustero-cyber-red-FP8` (gated; serving weights at
  repository root). `SERVED_NAME` stays `Qwen4-35B-A3B-filibustero-CYBER-RED`.
- `start.sh`: removed the old `fp8/` subfolder fallback; the HF snapshot root is
  used directly. Updated the tokenizer fallback comment.
- `README.md` and `AGENTS.md`: model repo ID, cache path, download commands, and
  config table aligned with the new repo; README version header bumped to v1.0.2.
- Verification: `bash -n` clean on the recipe scripts; `DRY_RUN=1 ./start.sh`
  with a stub cache resolved `models--dakeldani--qwen4-35b-a3b-filibustero-cyber-red-FP8`
  at the snapshot root and kept the T=3 loop env and DFlash2 drafter; the
  missing-model error names the new repo. No container started.

## v1.0.1 - 2026-12-28 — looped-qwen4: looped recurrent depth default (T=3), sidecar pinned to v2.2

Branch `looped-qwen4` (base `be3fe23`, v1.0.0).

- `scripts/config.sh`: `LOOP_PASSES` defaults to `3` (T=3, 72 effective layers);
  set `LOOP_PASSES=1` to return to stock 40-layer T=1 (no loop env passed).
  `LOOP_DIR` and `LOOP_CD_OMEGA` remain opt-in.
- `.env.example`: added `LOOP_PASSES=3` aligned with `config.sh`.
- `README.md`: Looped Recurrent Depth documented as default-on (T=3) in the
  intro, highlights, config table, and Looped section; `LOOP_PASSES=1` shown as
  the stock-T=1 override; added Quick Start step 3 "Download Looped Sidecar
  Adapters (Default T=3)" before start/stop (start/stop renumbered to step 4).
  Sidecar download URLs pinned to `sliderforthewin/Looped-Qwen4-35B-A3B` commit
  `1574631bdf25566d969a65292cc41234da4228c8` (v2.2; the HF repo has no tags, so
  a commit SHA is the pin) instead of floating `resolve/main`. Version header
  bumped to v1.0.1; added an agent-first pointer header directing agents to
  `AGENTS.md`.
- `AGENTS.md`: added top-to-bottom setup guide for agents — prerequisites, image
  build (`scripts/rebuild.sh`), model + DFlash2 downloads, pinned v2.2 sidecar
  adapter download and verification, configuration defaults, dry-run preflight,
  start/stop/query, log check for the loaded looped adapter, quality/bench
  commands, and working rules.
- `CHANGELOG.md`: detailed branch entries and version bump.
- bab cache: downloaded v2.2 adapters (`mlx/default_t2`, `mlx/default_t3`) to
  `~/.cache/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/`; `default_t3`
  JSON `gate_lora_rank=0`, `num_passes=3`, source sha256 `48a98257…`; sizes
  23,891,136 B (t2) / 24,515,568 B (t3).
- Verification: `bash -n start.sh scripts/config.sh scripts/banner.sh` clean;
  `DRY_RUN=1 ./start.sh` passes
  `TF_FLASHNEXT_LOOP_DIR=/huggingface/loop_adapters/Looped-Qwen4-35B-A3B/mlx/default_t3`
  and `TF_FLASHNEXT_LOOP_PASSES=3`; `LOOP_PASSES=1 DRY_RUN=1 ./start.sh` emits
  no loop env; pinned adapter URLs return HTTP 200; v2.2 safetensors header
  matches the loader (54 tensors, rank 128, `delta_rms_match: true`, `*_tanh`
  keys).

## v1.0.0 - 2026-12-27 — filibustero cyber-red is the only lane; CYBER plumbing removed

- `scripts/config.sh`: deleted the `CYBER` switch and the `MODEL_PRECISION` fp8/bf16
  stock-Qwen paths. `MODEL_ID`/`SERVED_NAME` are unconditionally
  `dakeldani/qwen4-35b-a3b-filibustero-cyber-red` /
  `Qwen4-35B-A3B-filibustero-CYBER-RED`. Plain `./start.sh` now boots cyber-red.
- `scripts/banner.sh`, `.env.example`, `start.sh` comments: `CYBER`/`MODEL_PRECISION`
  references removed; `.env.example` aligned with `config.sh` defaults
  (`CONTEXT=1048576`, `THINKING_BUDGET=0`, `THINKING_RESERVE=0`).
- README rewritten around filibustero cyber-red (model-card wording: red-team
  cybersecurity post-training, refusal-reduced cyber SFT repair, acceptable use
  and limitations). Performance/quality numbers replaced with the latest
  SparkDash runs on bab: decode `f5f7ff0c` + prefill `04ec14a9` (2026-12-27
  15:55 UTC) and quality-bench `d2594436` (19:03→20:25 UTC, overall 92.3%).
  Banner vendored to `.github/filibustero-cyber-red-banner.png` and referenced
  relatively — the HF `resolve` URL 401s unauthenticated (gated repo).
- Attribution kept: original recipe by MiaAI-Lab
  (https://github.com/MiaAI-Lab/Qwen4-35B-FP8-DGX-Spark), Recipe v1.1.
- Verification: `bash -n` clean; `DRY_RUN=1` only (no live boot). Downstream
  profiles in polgas-local dropped `CYBER=1` from their start/stop commands.

## 2026-12-27 — Upstream PRs #18, #12, #10, #24 applied (tool-loop fix 0f9c49b kept)

Applied on branch `qwen4-filibusterismo` (base `0f9c49b`, fork `dakeldani/Qwen4-35B-FP8-DGX-Spark`),
preserving `CYBER=1` filibustero-cyber-red FP8, DFlash2 drafter, 1M ctx defaults and the
`TENSORFOLD_REQUIRED_TOOL_GRAMMAR` fix (default 0 → `tool_choice="required"` degrades to auto).

- **#18** (warm-turn prompt-cache fix, backport of TensorFold `a0ed4cdab`): `TensorFold/zig/src/server/{warm.zig,root.zig}` + `warm_tool_turn_test.zig`; probes the post-tool-turn as the first tool result so agent turns reuse the prompt cache.
- **#12** (DFlash2 non-finite draft-row segfault + FP8 P·V NaN): `TensorFold/zig/kernels/cuda/flashnext_attn.cu`, `zig/qwen35_draft_frame_host.zig`, `zig/src/core/lanes/draft_tree.zig`, `zig/src/families/qwen3_5/cuda_draft*.zig`.
- **#10** (multi-threaded O_DIRECT FP8 expert loader): `TensorFold/zig/src/cuda/experts.zig`, `zig/src/families/flashnext/cuda_fp8_experts_load.zig`, `start.sh` `-e TF_FLASHNEXT_LOAD_THREADS=16`.
- **#24** (thinking cap/loop-guard/startup reliability): `scripts/config.sh`, `scripts/bench.py`, `.env.example`, `README.md`, `start.sh` — wired `--loop-guard`, `--tool-think-close`, `WAIT_TIMEOUT=1800`, `ensure_hf_cli`/`download_repo`. `THINKING_BUDGET=0` and `THINKING_RESERVE=0` override the PR defaults (2048) to preserve xhigh depth; `LOOP_GUARD=1` and `TOOL_THINK_CLOSE=1` supply the flags from `start.sh`, so only `--loop-guard-stop` is passed as USER_ARGS (no duplicates).

**Conflicts resolved by hand:** `start.sh` `git apply --3way` conflict on the model-lookup hunk (our `fp8/` subfolder check vs #24's `download_repo` auto-download) — kept both, with the fp8/ check also after the download branch.

**Verification:** `bash -n` clean; `DRY_RUN=1` flags confirmed (`--context`, `--thinking`, `--loop-guard`, `--tool-think-close`, `--vision --vision-max-images 50`, `--drafter <DFlash2>`, `TF_FLASHNEXT_LOAD_THREADS=16`, no thinking-budget — 0 restores unlimited). Rebuilt `tensorfold:source` (`sha256:273d5c42…`, 460s) via `./scripts/rebuild.sh`; started engine, `scripts/quality_check.py` **7/7**, `/health` ok, `/v1/models` `tool_choice_required: false`, direct `tool_choice="required"` 1-call probe finished in 2 turns with `finish=stop` / `42`. Stopped again via `./stop.sh`; `:8888` not listening. Gateway untouched.
