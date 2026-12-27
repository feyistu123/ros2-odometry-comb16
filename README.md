# ROS 2 Odometry - Combination 16 (cuVSLAM & OpenVINS)

Lecture 4 assignment repository for Combination 16 (Introduction to Robotics and Intelligent Systems, BSc in Software Engineering):
- Paper 7: cuVSLAM (Korovko et al., arXiv 2025) - GPU-accelerated stereo visual odometry/SLAM (requires ROS 2 Jazzy and NVIDIA Ampere+ GPU with >= 8 GB VRAM; not replicated on VM).
- Paper 8: OpenVINS (rpng/open_vins, ov_msckf, Geneva et al., ICRA 2020) - replicated in ROS 2 Humble on EuRoC MAV V1_01_easy inside Ubuntu 22.04 VirtualBox VM (4 vCPUs, 8 GB RAM).

## Repository Layout
- configs/ - ROS 2 / OpenVINS parameter notes and bag metadata fixes.
- report/ - Finalized technical report (.docx / .pdf) and figures.
- results/ - Ground-truth reference (gt_tum.txt), evo_ape summaries, RViz2 screenshots, and ablation plots.
- scripts/ - bag_to_tum.py and eval_ablation_bag.sh.

## Reproducing a Baseline Run (stereo_slam)
Run in three terminals (avoid --loop so timestamps never jump backward):
1. Launch OpenVINS: ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=true
2. Record /ov_msckf/odomimu: ros2 bag record /ov_msckf/odomimu -o bag_stereo_slam
3. Play V1_01_easy at reduced rate: ros2 bag play /home/feyo/euroc_bag/V1_01_easy_ros2 -r 0.25 --read-ahead-queue-size 1000

In RViz2, set Fixed Frame to global and enable Path (/ov_msckf/pathimu) and TF.

## Deserializing Bags & Evaluating with evo_ape
Use scripts/eval_ablation_bag.sh (backed by scripts/bag_to_tum.py and rclpy.serialization.deserialize_message):
~/comb16/ros2-odometry-comb16/scripts/eval_ablation_bag.sh ~/comb16/ros2-odometry-comb16/results/ablation/bag_stereo_slam ~/comb16/ros2-odometry-comb16/results/gt_tum.txt ~/comb16/ros2-odometry-comb16/results/ablation/stereo_slam_run1

## Part 6 Ablation Summary (V1_01_easy, SE(3) Umeyama Aligned)
- stereo_slam: Mean Pos ATE 0.481 m (RMSE 0.510), Mean Ori ATE 9.259 deg (RMSE 9.342)
- stereo_vio: Mean Pos ATE 0.438 m (RMSE 0.482), Mean Ori ATE 11.656 deg (RMSE 11.781)
- mono_slam: Mean Pos ATE 5741.406 m (RMSE 6904.945), Mean Ori ATE 171.770 deg (RMSE 171.812) - diverged in VM
- mono_vio: Mean Pos ATE 0.136 m (RMSE 0.149), Mean Ori ATE 5.437 deg (RMSE 5.472) - lowest VM error
