#!/usr/bin/env bash
set -eo pipefail
BAG_DIR="$1"
GT_TUM="$2"
OUT_PREFIX="$3"
EST_TUM="${OUT_PREFIX}.tum"

set +u
source /opt/ros/humble/setup.bash
set -u

python3 /tmp/bag_to_tum.py "$BAG_DIR" "$EST_TUM"

echo "=== FIRST 3 POSES (sanity check) ==="
head -n 3 "$EST_TUM"

echo "=== POS APE (m) ==="
~/evo_venv/bin/evo_ape tum "$GT_TUM" "$EST_TUM" -va --t_max_diff 0.5 \
  | tee "${OUT_PREFIX}_pos.txt"

echo "=== ORI APE (deg) ==="
~/evo_venv/bin/evo_ape tum "$GT_TUM" "$EST_TUM" -va -r angle_deg --t_max_diff 0.5 \
  | tee "${OUT_PREFIX}_ori.txt"
