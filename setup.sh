#!/usr/bin/env bash
# One-shot setup: ROS 2 Humble + Gazebo Fortress + dev tools, then build this workspace.
# Target: Ubuntu 22.04 (jammy) with an existing NVIDIA driver (Vast.ai + Selkies).
# Safe to re-run. Does NOT run 'apt upgrade' and does not touch NVIDIA/Xorg packages.
#
#   git clone https://github.com/rla8127/ros2_ws.git ~/ros2_ws
#   cd ~/ros2_ws && ./setup.sh
set -euo pipefail

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
export DEBIAN_FRONTEND=noninteractive
WS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

. /etc/os-release
if [ "${UBUNTU_CODENAME:-}" != "jammy" ]; then
  echo "This script targets Ubuntu 22.04 (jammy). Found: ${PRETTY_NAME}" >&2
  echo "For 24.04 use ROS 2 Jazzy + Gazebo Harmonic instead." >&2
  exit 1
fi

echo "== [1/6] System check"
nvidia-smi --query-gpu=name,driver_version --format=csv,noheader || echo "WARN: nvidia-smi not available"

echo "== [2/6] ROS 2 apt repository (ros2-apt-source)"
$SUDO apt-get update -q
$SUDO apt-get install -y -q curl software-properties-common gnupg lsb-release mesa-utils
if ! dpkg -s ros2-apt-source >/dev/null 2>&1; then
  VER=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F '"tag_name"' | awk -F'"' '{print $4}')
  TMP=$(mktemp -d)
  curl -sL -o "$TMP/ros2-apt-source.deb" \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${VER}/ros2-apt-source_${VER}.${UBUNTU_CODENAME}_all.deb"
  $SUDO dpkg -i "$TMP/ros2-apt-source.deb"
  rm -rf "$TMP"
  $SUDO apt-get update -q
fi

echo "== [3/6] Install ROS 2 Humble desktop, Gazebo Fortress, ros_gz, dev tools"
$SUDO apt-get install -y -q \
  ros-humble-desktop ros-humble-ros-gz ignition-fortress \
  ros-dev-tools python3-colcon-common-extensions python3-rosdep

echo "== [4/6] rosdep"
[ -f /etc/ros/rosdep/sources.list.d/20-default.list ] || $SUDO rosdep init
rosdep update

echo "== [5/6] Build workspace"
set +u; source /opt/ros/humble/setup.bash; set -u
cd "$WS_DIR"
rosdep install --from-paths src -y --ignore-src
colcon build --symlink-install

echo "== [6/6] Done"
nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | sed 's/^/NVIDIA driver (unchanged): /' || true
cat <<'EOF'

Next:
  source ~/ros2_ws/env.sh            # DISPLAY=:0 + ROS env (GUI -> Selkies desktop)
  glxinfo -B | grep renderer         # should be NVIDIA, not llvmpipe
  ros2 launch gz_sim_check diff_drive_sim.launch.py rviz:=true
EOF
