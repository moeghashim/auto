# Runpod RTX A6000 Setup

This repo is now aligned to the upstream CUDA version of `karpathy/autoresearch`, which is the correct variant for Runpod.

## Recommended Pod

- Product: Runpod Pod
- Cloud: Community Cloud for the cheapest workable option
- GPU: RTX A6000
- Current price: `$0.33/hr` on Community Cloud, `$0.49/hr` on Secure Cloud
- Current hardware listing: `48GB` VRAM, `50GB` RAM, `9` vCPUs
- Good starting budget: 8 hours costs about `$2.64` on Community Cloud

## Pod Template

Use Runpod's PyTorch image or a custom template based on:

```text
runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404
```

That image is documented by Runpod and already includes CUDA support, which is the lowest-friction path for this repo.

## Storage

- Container disk: `60GB` recommended
- Network volume: optional

Use a network volume only if you want the repo, cache, and logs to survive pod deletion. For a single overnight run, container disk is enough.

## Launch Flow

1. Create a Pod with `RTX A6000` on Community Cloud.
2. Choose the PyTorch image above.
3. SSH into the pod.
4. Clone this repo or your fork, then run:

```bash
git clone <your-repo-url>
cd autoresearch
bash scripts/runpod_a6000_setup.sh
```

5. Create the experiment branch and record the baseline:

```bash
bash scripts/runpod_a6000_start_experiment.sh mar16-a6000
```

## Notes For RTX A6000

Start with upstream defaults first. Do not pre-emptively shrink the model.

If the first training run OOMs on `48GB`, change knobs in this order:

1. Lower `TOTAL_BATCH_SIZE` in `train.py`
2. Lower `DEVICE_BATCH_SIZE` in `train.py`
3. If needed, lower `DEPTH`

Prefer keeping `MAX_SEQ_LEN` and `EVAL_TOKENS` unchanged at first so your baseline stays closer to upstream.

## What The Start Script Does

`scripts/runpod_a6000_start_experiment.sh <tag>` will:

1. Create `autoresearch/<tag>` from `master`
2. Initialize `results.tsv` if needed
3. Run the baseline into `logs/baseline-<timestamp>.log`
4. Append the baseline row to `results.tsv`
5. Print the exact summary values so you can verify the pod is healthy

Example:

```bash
bash scripts/runpod_a6000_start_experiment.sh mar16-a6000
```

## Sources

- https://github.com/karpathy/autoresearch
- https://www.runpod.io/gpu/a6000
- https://docs.runpod.io/pods/templates/create-custom-template
