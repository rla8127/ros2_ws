# Source this from an SSH terminal:  source ~/ros2_ws/env.sh
# GUI apps then open on the Selkies desktop (:0) and render on the NVIDIA GPU.
export DISPLAY=:0
export XAUTHORITY=/home/user/.Xauthority   # desktop session user's X cookie (no xhost changes)
# Optional: silences the harmless Mesa "failed to create dri2 screen" EGL warning
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
source /opt/ros/humble/setup.bash
[ -f "$HOME/ros2_ws/install/setup.bash" ] && source "$HOME/ros2_ws/install/setup.bash"
