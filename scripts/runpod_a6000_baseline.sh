#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"
mkdir -p logs

stamp="$(date +%Y%m%d-%H%M%S)"
log_path="logs/baseline-${stamp}.log"

echo "Running baseline. Log: ${log_path}"
uv run train.py > "${log_path}" 2>&1

echo
echo "Summary:"
grep -E '^val_bpb:|^training_seconds:|^total_seconds:|^peak_vram_mb:|^mfu_percent:|^total_tokens_M:|^num_steps:|^num_params_M:|^depth:' "${log_path}"

echo
echo "If this completed cleanly, you're ready to hand the repo to Codex/Claude with program.md."
