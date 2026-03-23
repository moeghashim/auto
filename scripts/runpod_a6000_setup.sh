#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

mkdir -p logs

echo "GPU info:"
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader

echo "Installing Python environment with uv..."
uv python install 3.12
uv sync --python 3.12

echo "Checking CUDA visibility from torch..."
uv run python - <<'PY'
import torch
print(f"torch={torch.__version__}")
print(f"cuda_available={torch.cuda.is_available()}")
if not torch.cuda.is_available():
    raise SystemExit("CUDA is not available inside the pod.")
print(f"gpu={torch.cuda.get_device_name(0)}")
print(f"capability={torch.cuda.get_device_capability(0)}")
print(f"vram_gb={torch.cuda.get_device_properties(0).total_memory / 1024**3:.1f}")
PY

echo "Running one-time data preparation..."
uv run prepare.py

if [ ! -f results.tsv ]; then
  printf "commit\tval_bpb\tmemory_gb\tstatus\tdescription\n" > results.tsv
fi

echo "Setup complete."
echo "Next: bash scripts/runpod_a6000_baseline.sh"
