# The start.sh banner: QWEN 4 in block letters, with MIA AI LAB under it. Sourced by start.sh, which sets C, D and R.
banner() {
  local c=${C:-} d=${D:-} r=${R:-}
  local variant="filibustero-CYBER-RED 35B FP8"
  [[ -n "${LOOP_PASSES:-}" && "${LOOP_PASSES:-1}" != "1" ]] && variant="${variant} · Looped T=${LOOP_PASSES}"
  printf '%s' "$c"
  cat <<'ART'
   ██████╗ ██╗    ██╗███████╗███╗   ██╗    ██╗  ██╗
  ██╔═══██╗██║    ██║██╔════╝████╗  ██║    ██║  ██║
  ██║   ██║██║ █╗ ██║█████╗  ██╔██╗ ██║    ███████║
  ██║▄▄ ██║██║███╗██║██╔══╝  ██║╚██╗██║    ╚════██║
  ╚██████╔╝╚███╔███╔╝███████╗██║ ╚████║         ██║
   ╚══▀▀═╝  ╚══╝╚══╝ ╚══════╝╚═╝  ╚═══╝         ╚═╝
ART
  printf '%s  %s · TensorFold (flashnext) · one DGX Spark%s\n' "$d" "$variant" "$r"
  printf '%s  M I A   A I   L A B%s\n' "$c" "$r"
}
