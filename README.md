# ROS 2 Humble + Gazebo Fortress GPU 개발 환경 (Vast.ai / Selkies)

검증일: 2026-12-02

> 학습 계획: [ROADMAP.md](ROADMAP.md)

## 빠른 시작 (새 Vast.ai 인스턴스, Ubuntu 22.04 + NVIDIA + Selkies)

```bash
git clone https://github.com/rla8127/ros2_ws.git ~/ros2_ws
cd ~/ros2_ws && ./setup.sh          # 설치 + rosdep + colcon build (다시 실행해도 안전, apt upgrade 안 함)
source ~/ros2_ws/env.sh             # GUI → Selkies 화면(:0), ROS 환경
glxinfo -B | grep renderer          # NVIDIA 확인 (llvmpipe면 7장 참고)
ros2 launch gz_sim_check diff_drive_sim.launch.py rviz:=true
```

> 데스크톱 사용자 이름이 `user`가 아니면 `env.sh`의 `XAUTHORITY` 경로를 바꾸세요.
> 확인 방법: `cat /proc/$(pgrep -x plasmashell)/environ | tr '\0' '\n' | grep -E 'DISPLAY|XAUTH'`

## 1. 시스템 정보

| 항목 | 값 |
|---|---|
| OS | Ubuntu 22.04.5 LTS (jammy), x86_64, kernel 6.8.0-87 |
| CPU | Intel Xeon W-2133 @ 3.60GHz, 5 vCPU |
| RAM | 49 GiB (swap 없음) |
| Disk | `/` 69G (설치 후 여유 약 45G) |
| GPU | NVIDIA GeForce RTX 5070, 12 GB |
| Driver | 580.105.08 (open kernel module), CUDA 13.0. 설치 과정에서 변경하지 않음 |
| Desktop | Xorg `:0` (sddm) + KDE Plasma (kwin_x11), 세션 사용자 `user`, Selkies-GStreamer |
| 화면 | 1024x768 (Selkies `--enable_resize=false`) |

## 2. SSH 터미널에서 GUI를 Selkies 화면으로 띄우기

```bash
source ~/ros2_ws/env.sh
```

`env.sh`가 설정하는 내용:
- `DISPLAY=:0`
- `XAUTHORITY=/home/user/.Xauthority`: 데스크톱 사용자의 X 쿠키를 사용합니다. `xhost +` 같은 접근 제어 해제는 하지 않습니다.
- `__EGL_VENDOR_LIBRARY_FILENAMES=.../10_nvidia.json` (선택): 무해한 Mesa EGL 경고를 숨깁니다.
- ROS 2 Humble과 이 워크스페이스의 `setup.bash`를 source 합니다.

새 터미널마다 자동으로 적용하려면 직접 추가하세요(선택):
```bash
echo '[ -f ~/ros2_ws/env.sh ] && source ~/ros2_ws/env.sh' >> ~/.bashrc
```

GPU 렌더링 확인:
```bash
glxinfo -B | grep -E 'renderer|version'    # NVIDIA GeForce RTX 5070 이어야 함 (llvmpipe 아님)
__GL_SYNC_TO_VBLANK=0 glxgears             # 측정값 약 15,000 FPS
```

## 3. 설치 명령 (실행 완료)

```bash
# ROS 2 공식 apt 저장소 (ros2-apt-source 패키지 방식)
sudo apt update && sudo apt install -y curl software-properties-common
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F '"tag_name"' | awk -F'"' '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb \
  "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo $UBUNTU_CODENAME)_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
sudo apt update

# ROS 2 Desktop(RViz2 포함), Gazebo Fortress, ros_gz, 개발 도구
# 주의: NVIDIA 드라이버 보호를 위해 'apt upgrade'는 실행하지 않았음
sudo apt install -y ros-humble-desktop ros-humble-ros-gz ignition-fortress \
     ros-dev-tools python3-colcon-common-extensions python3-rosdep

# rosdep
sudo rosdep init
rosdep update
```

설치된 버전: ROS 2 Humble, Gazebo Fortress (`ign gazebo` 6.18.0), colcon, rosdep 0.27.0.
설치 전에 `apt-get install -s`로 시뮬레이션해서 NVIDIA/Xorg 패키지가 변경되거나 제거되지 않는 것을 확인했습니다. Mesa는 `-dev` 헤더만 추가됩니다.

## 4. 워크스페이스 빌드

```bash
cd ~/ros2_ws
source /opt/ros/humble/setup.bash
rosdep install --from-paths src -y --ignore-src
colcon build --symlink-install
source install/setup.bash
```

패키지 `src/gz_sim_check`: Gazebo `diff_drive.sdf` 월드, `ros_gz_bridge`, ROS 2에서 cmd_vel 퍼블리시, RViz2(선택)를 한 번에 실행합니다.

## 5. 실행 및 검증

### 5.1 talker / listener (C++ → Python)
```bash
source ~/ros2_ws/env.sh
ros2 run demo_nodes_cpp talker      # 터미널 1
ros2 run demo_nodes_py listener     # 터미널 2 → "I heard: [Hello World: N]"
```

### 5.2 RViz2
```bash
source ~/ros2_ws/env.sh
rviz2          # 로그에 "OpenGl version: 4.6 (GLSL 4.6)" 출력, nvidia-smi에 rviz2 프로세스 표시
```

### 5.3 Gazebo 기본 월드만 실행
```bash
source ~/ros2_ws/env.sh
ign gazebo -r shapes.sdf          # 또는 diff_drive.sdf, rolling_shapes.sdf
```

### 5.4 Gazebo + ROS 2 로봇 주행 (+ RViz2)
```bash
source ~/ros2_ws/env.sh
ros2 launch gz_sim_check diff_drive_sim.launch.py rviz:=true
# 인자: rviz:=true|false (기본 false), drive:=true|false (기본 true, 파란 로봇이 원을 그리며 주행)

# 다른 터미널에서 확인
ros2 topic echo /model/vehicle_blue/odometry --field pose.pose.position
ros2 topic hz /clock                                   # 약 1000 Hz → 실시간 계수 약 1.0
# 직접 조종 (drive:=false 로 실행한 경우)
ros2 topic pub -r 10 /model/vehicle_blue/cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.5}}'
```
브리지되는 토픽: `/clock`, `/model/vehicle_blue/cmd_vel` (ROS→GZ), `/model/vehicle_blue/odometry` (GZ→ROS).

화면이 잠겨 있을 때 Gazebo 렌더 결과를 캡처하려면:
```bash
ign service -s /gui/screenshot --reqtype ignition.msgs.StringMsg \
  --reptype ignition.msgs.Boolean --timeout 5000 --req 'data: "/root"'
```

종료: `pkill -f 'ros2 launch gz_sim_check'; pkill -f 'ign gazebo'`

## 6. GPU 사용량 및 로그 점검

```bash
nvidia-smi                     # Xorg, kwin, rviz2, "ign gazebo gui" 가 G(그래픽) 프로세스로 표시
nvidia-smi dmon -s um          # sm%, enc%(Selkies NVENC), 메모리
sudo dmesg | grep -iE 'nvrm|xid'
```

시뮬레이션 + RViz2 실행 중 측정값: GPU 메모리 약 895 MiB / 12 GB (gazebo gui 181 MiB), SM 7–10 %, NVENC 4 %. Xid 오류 없음.

## 7. 알려진 사항 / 트러블슈팅

- **`libEGL warning: egl: failed to create dri2 screen`**: glvnd가 Mesa EGL 벤더도 시도하다가 NVIDIA X 화면에서 실패할 때 나오는 메시지입니다. 실제 렌더링은 NVIDIA EGL로 진행되므로 무해합니다. `env.sh`의 `__EGL_VENDOR_LIBRARY_FILENAMES`로 숨길 수 있습니다.
- **RViz2 `Fixed Frame: No tf data`**: TF 퍼블리셔가 없을 때 나오는 정상 경고입니다. launch 파일은 `-f vehicle_blue/odom`으로 시작합니다.
- **Selkies 화면 잠금(KDE kscreenlocker)**: 입력이 없으면 화면이 잠깁니다. 시뮬레이션은 계속 동작하며, Selkies에서 `user` 비밀번호로 잠금을 해제하면 됩니다. 잠금 설정은 변경하지 않았습니다.
- **llvmpipe가 보이면**: `DISPLAY`/`XAUTHORITY`가 `:0`/`/home/user/.Xauthority`인지, Xvfb 같은 다른 디스플레이가 아닌지 확인하세요. `ls /usr/share/glvnd/egl_vendor.d/`에 `10_nvidia.json`이 있어야 합니다.
- **root로 실행 시**: Gazebo/RViz 설정은 `/root/.ignition`, `/root/.rviz2`에 저장됩니다.
