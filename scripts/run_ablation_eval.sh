#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GT_FILE="${1:-$REPO_ROOT/results/gt_tum.txt}"
ABLATION_DIR="${2:-$REPO_ROOT/results/ablation}"
EVAL_SCRIPT="$REPO_ROOT/scripts/eval_ablation_bag.sh"

for cfg in stereo_slam stereo_vio mono_slam mono_vio; do
  bag_path="$ABLATION_DIR/bag_${cfg}"
  out_prefix="$ABLATION_DIR/${cfg}_run1"
  if [ -d "$bag_path" ]; then
    echo "=== Evaluating $cfg ==="
    "$EVAL_SCRIPT" "$bag_path" "$GT_FILE" "$out_prefix"
  else
    echo "=== Skipping $cfg (missing $bag_path) ==="
  fi
done
