#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <run-tag>"
  exit 1
fi

tag="$1"
branch="autoresearch/${tag}"

export PATH="$HOME/.local/bin:$PATH"
mkdir -p logs

current_branch="$(git branch --show-current)"
if [ "${current_branch}" != "master" ]; then
  echo "Expected to start from master, found ${current_branch}."
  exit 1
fi

if git show-ref --verify --quiet "refs/heads/${branch}"; then
  echo "Branch ${branch} already exists."
  exit 1
fi

git checkout -b "${branch}"

if [ ! -f results.tsv ]; then
  printf "commit\tval_bpb\tmemory_gb\tstatus\tdescription\n" > results.tsv
fi

stamp="$(date +%Y%m%d-%H%M%S)"
log_path="logs/baseline-${stamp}.log"

echo "Running baseline on ${branch}. Log: ${log_path}"
uv run train.py > "${log_path}" 2>&1

val_bpb="$(grep '^val_bpb:' "${log_path}" | awk '{print $2}')"
peak_vram_mb="$(grep '^peak_vram_mb:' "${log_path}" | awk '{print $2}')"

if [ -z "${val_bpb}" ] || [ -z "${peak_vram_mb}" ]; then
  echo "Baseline did not finish cleanly. Inspect ${log_path}"
  tail -n 50 "${log_path}" || true
  exit 1
fi

memory_gb="$(awk -v mb="${peak_vram_mb}" 'BEGIN { printf "%.1f", mb / 1024 }')"
commit_hash="$(git rev-parse --short HEAD)"
printf "%s\t%s\t%s\tkeep\tbaseline\n" "${commit_hash}" "${val_bpb}" "${memory_gb}" >> results.tsv

echo
echo "Baseline recorded in results.tsv"
grep -E '^val_bpb:|^training_seconds:|^total_seconds:|^peak_vram_mb:|^mfu_percent:|^total_tokens_M:|^num_steps:|^num_params_M:|^depth:' "${log_path}"
echo
echo "Next step: point Codex or Claude at program.md and continue from ${branch}."
