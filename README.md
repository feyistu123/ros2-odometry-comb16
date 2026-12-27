# ROS 2 Odometry — Combination 16 (cuVSLAM & OpenVINS)

Lecture 4 assignment repository for **Combination 16** (*Introduction to Robotics and Intelligent Systems*, BSc in Software Engineering).

- **Paper 7 — cuVSLAM** (Korovko et al., arXiv 2025): GPU-accelerated stereo visual odometry/SLAM. Not replicated inside the VirtualBox VM due to environment/hardware constraints (ROS 2 Jazzy + NVIDIA Ampere+ GPU with >= 8 GB VRAM).
- **Paper 8 — OpenVINS** (`ov_msckf`, Geneva et al., ICRA 2020): Replicated in **ROS 2 Humble** on **EuRoC MAV `V1_01_easy`** inside an **Ubuntu 22.04 VirtualBox VM** (4 vCPUs, 7.8 GiB RAM, 3.8 GiB swap).

## Video Links & Deliverables

- **Recorded Run Video (RViz2 / OpenVINS Demo):** https://drive.google.com/drive/folders/1h3OSVnowvVbqiu-yejZDLHZMpHBfyujK?usp=sharing
- **Presentation Video Recording:** `TODO: ADD_PRESENTATION_VIDEO_LINK`
- **Technical Report:** https://github.com/feyistu123/ros2-odometry-comb16/tree/main/report (finalized pdf and figures)

## Source Code & Raw Data Repositories

- **OpenVINS Repository:** https://github.com/rpng/open_vins
- **cuVSLAM Library Repository:** https://github.com/nvidia-isaac/cuVSLAM
- **Isaac ROS Visual SLAM (ROS 2 wrapper):** https://github.com/NVIDIA-ISAAC-ROS/isaac_ros_visual_slam
- **EuRoC MAV Dataset (ETH Zurich ASL):** https://projects.asl.ethz.ch/datasets/euroc-mav/ (`V1_01_easy` ASL dataset + ground truth)

## Repository Layout

ros2-odometry-comb16/
├── .gitignore
├── README.md
├── configs/
│   └── part3_params.yaml          # OpenVINS parameter overrides & notes
├── report/
│   └── figures/                   # Trajectory, speed, RPY, and ATE plots
├── results/
│   ├── ablation/                  # Bag metadata, evo_ape pos/ori summaries, comparison plot
│   ├── ov_run1/                   # Initial baseline run metadata
│   ├── part3/env_check.txt        # VM & ROS 2 environment verification
│   ├── est_tum.txt
│   ├── est_tum_clean.txt
│   └── gt_tum.txt                 # EuRoC V1_01_easy ground truth (TUM format)
└── scripts/
    ├── bag_to_tum.py              # Deserializes nav_msgs/msg/Odometry bags to TUM
    ├── eval_ablation_bag.sh       # Converts a bag to TUM and runs evo_ape (pos & ori)
    └── run_ablation_eval.sh       # Batch wrapper over all 4 ablation configs

## End-to-End Setup (From Scratch)

1. Install Ubuntu 22.04 LTS + ROS 2 Humble and verify `/opt/ros/humble/setup.bash` and `rviz2`.
2. Build OpenVINS in a colcon workspace (`~/ov_ws`) and verify `~/ov_ws/install/setup.bash`.
3. Create the `evo` Python virtual environment at `~/evo_venv` with `evo_ape` and `evo_traj` installed.
4. Prepare the EuRoC `V1_01_easy` ROS 2 bag (kept outside Git via `.gitignore`, e.g., `/home/feyo/euroc_bag/V1_01_easy_ros2`) and place the ground-truth TUM reference at `results/gt_tum.txt`.
5. Clone this repository:

git clone https://github.com/feyistu123/ros2-odometry-comb16.git ~/comb16/ros2-odometry-comb16
cd ~/comb16/ros2-odometry-comb16
chmod +x scripts/eval_ablation_bag.sh scripts/run_ablation_eval.sh

## Step-by-Step Baseline Replication (stereo_slam)

Do not pass `--loop` to `ros2 bag play` so timestamps never jump backward.

Terminal 1 — Launch OpenVINS:

set +u
source /opt/ros/humble/setup.bash
source ~/ov_ws/install/setup.bash
set -u
ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=true

Terminal 2 — Record `/ov_msckf/odomimu`:

set +u
source /opt/ros/humble/setup.bash
set -u
cd ~/comb16/ros2-odometry-comb16/results/ablation
ros2 bag record /ov_msckf/odomimu -o bag_stereo_slam

Terminal 3 — Play `V1_01_easy` at reduced rate:

set +u
source /opt/ros/humble/setup.bash
set -u
ros2 bag play /home/feyo/euroc_bag/V1_01_easy_ros2 -r 0.25 --read-ahead-queue-size 1000

Stop Terminal 2 (`Ctrl+C`) first, then Terminal 1 (`Ctrl+C`) after playback finishes.

### RViz2 Visualization Checklist

- **Fixed Frame:** `global` (OpenVINS does not default to `map`).
- **Displays:** Enable **Path** (`/ov_msckf/pathimu`) and **TF** with a 1 m grid.

## Part 6: Ablation Study Workflow

Repeat the 3-terminal recording procedure for each configuration on `V1_01_easy`, saving bags into `results/ablation/bag_<config>`:

| Configuration | Cameras | SLAM Landmarks | Setup Notes |
| :--- | :--- | :--- | :--- |
| `stereo_slam` | Stereo (`cam0` + `cam1`) + IMU | Enabled | `use_stereo:=true`, SLAM landmarks enabled |
| `stereo_vio` | Stereo (`cam0` + `cam1`) + IMU | Disabled | `use_stereo:=true`, SLAM landmarks disabled |
| `mono_slam` | Monocular (`cam0`) + IMU | Enabled | Mono config, SLAM landmarks enabled |
| `mono_vio` | Monocular (`cam0`) + IMU | Disabled | Mono config, SLAM landmarks disabled |

### Deserializing Bags & Running `evo_ape`

Manual CDR byte-offset parsing caused `nan` values and float overflows on `nav_msgs/msg/Odometry`. Use `scripts/bag_to_tum.py` (backed by `rclpy.serialization.deserialize_message`) via `scripts/eval_ablation_bag.sh`:

~/comb16/ros2-odometry-comb16/scripts/eval_ablation_bag.sh \
  ~/comb16/ros2-odometry-comb16/results/ablation/bag_stereo_slam \
  ~/comb16/ros2-odometry-comb16/results/gt_tum.txt \
  ~/comb16/ros2-odometry-comb16/results/ablation/stereo_slam_run1

Or run all four configurations in batch:

~/comb16/ros2-odometry-comb16/scripts/run_ablation_eval.sh

## Part 6 Ablation Results (`V1_01_easy`, SE(3) Umeyama Aligned)

| Configuration | Cameras | SLAM Landmarks | Mean Pos ATE (m) | RMSE Pos ATE (m) | Mean Ori ATE (deg) | RMSE Ori ATE (deg) | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `stereo_slam` | Stereo (`cam0`+`cam1`) | Enabled | 0.481 | 0.510 | 9.259 | 9.342 | Converged (17,469 pairs) |
| `stereo_vio` | Stereo (`cam0`+`cam1`) | Disabled | 0.438 | 0.482 | 11.656 | 11.781 | Converged (17,227 pairs) |
| `mono_slam` | Mono (`cam0`) | Enabled | 5741.406 | 6904.945 | 171.770 | 171.812 | Diverged / scale drift in VM |
| `mono_vio` | Mono (`cam0`) | Disabled | 0.136 | 0.149 | 5.437 | 5.472 | Converged (lowest VM error) |
