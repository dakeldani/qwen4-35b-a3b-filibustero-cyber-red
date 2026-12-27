# Changelog — qwen4-filibusterismo (bab)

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
