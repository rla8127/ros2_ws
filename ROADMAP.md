# 로보틱스 엔지니어 로드맵

작성일: 2026-12-02 · 이 저장소(`ros2_ws`)를 실습 기지로 삼아 단계별로 프로젝트를 쌓아 가는 계획.

---

## 0. 현재 위치

- [x] 클라우드 GPU 실습 환경: Vast.ai, RTX 5070 12GB, Ubuntu 22.04, Selkies 원격 데스크톱
- [x] ROS 2 Humble, Gazebo Fortress, RViz2, ros_gz, colcon, rosdep 설치 및 GPU 렌더링 검증
- [x] talker/listener 통신, Gazebo diff_drive 로봇을 ROS 2 `cmd_vel`로 주행 (`gz_sim_check`)
- [x] `setup.sh`로 인스턴스를 새로 만들어도 재설치 가능, GitHub로 기록 보존

**→ "환경 구축"은 끝났습니다. 이제부터는 "로봇이 스스로 무언가를 하게 만드는" 단계입니다.**

### 버전에 대해 먼저 알아둘 것
| 조합 | 상태 (2026-12 기준) |
|---|---|
| Ubuntu 22.04 + ROS 2 Humble + Gazebo Fortress | Fortress는 2026-09 지원 종료, Humble은 2027-05 종료 예정. **지금 학습에는 충분** |
| Ubuntu 24.04 + ROS 2 Jazzy + Gazebo Harmonic | LTS, 2028~2029년까지 지원. **현업/신규 프로젝트 표준. 2단계쯤 이쪽으로 이전 권장** |

> 최신 배포판 목록은 [REP-2000](https://www.ros.org/reps/rep-2000.html)에서 확인. 개념(토픽·TF·Nav2·MoveIt)은 버전이 바뀌어도 그대로 통합니다.
> Vast.ai 템플릿을 Ubuntu 24.04로 고르고 `setup.sh`의 `humble`→`jazzy`, `ros-humble-ros-gz ignition-fortress`→`ros-jazzy-ros-gz`(Harmonic 포함)로 바꾸면 이전 끝. `ign`→`gz`, `ignition.msgs`→`gz.msgs` 이름만 바뀝니다.

---

## 1. 큰 그림

```
[1] 기초 체력 ─ Linux · Git · Python · C++ · 수학
      │
[2] ROS 2 핵심 ─ 노드/토픽/서비스/액션 · launch · TF2 · URDF
      │
[3] 나만의 로봇 시뮬레이션 ─ URDF/xacro · 센서 · ros2_control
      │
      ├──[4A] 자율주행(Navigation) ─ SLAM · Nav2 · 측위
      ├──[4B] 매니퓰레이션 ─ 기구학 · MoveIt 2 · Pick&Place
      └──[4C] 인지(Perception) ─ OpenCV · 포인트클라우드 · 딥러닝(GPU)
      │
[5] 로봇 학습 ─ 강화학습 · 모방학습 (GPU 활용)
      │
[6] 실물 하드웨어 ─ 마이크로컨트롤러 · micro-ROS · 저가형 로봇
      │
[7] 엔지니어링 역량 ─ 테스트 · CI · Docker · 디버깅 · 협업
      │
[8] 포트폴리오 & 취업 ─ 전문 분야 1개 깊게 + 나머지 넓게
```

**예상 기간 (주 10~15시간 기준 대략치):** 1~3단계 3~4개월 → 4단계 4~6개월 → 5~7단계 4~6개월. 총 약 12~18개월.
속도보다 **각 단계마다 GitHub에 동작하는 결과물 + 데모 영상**을 남기는 것이 핵심입니다.

---

## 2. 단계별 상세

각 단계: **배울 것 → 이 환경에서 할 프로젝트 → 완료 기준(체크)**

### [1] 기초 체력 (병행, 4~8주)
**배울 것**
- Linux: 셸, 프로세스/권한, `ssh`, `tmux`, `apt`, 환경변수 (이미 많이 해 봄)
- Git/GitHub: branch, PR, `.gitignore`, 커밋 메시지
- Python: 클래스, 타입힌트, `numpy`
- **C++17**: 클래스, 스마트 포인터, 람다, STL, CMake. ROS 2 현업 코드의 대부분이 C++
- 수학: 선형대수(행렬, 회전), **좌표 변환(회전행렬·쿼터니언·동차변환)**, 확률 기초

**프로젝트**
- `numpy`로 2D/3D 회전·동차변환 직접 구현 → 쿼터니언 ↔ 오일러 변환 검증 스크립트

**완료 기준**
- [ ] 쿼터니언이 왜 필요한지(짐벌락) 설명 가능
- [ ] CMake로 C++ 프로젝트 하나 빌드 가능

### [2] ROS 2 핵심 (4~6주)
**배울 것**
- 노드, 토픽(pub/sub), 서비스, **액션**, 파라미터, launch(Python), QoS
- `rclcpp`(C++)와 `rclpy`(Python) 둘 다
- **TF2**(좌표계 트리), `ros2 bag` 기록/재생, `rqt_graph`, RViz2
- 패키지 구조, `colcon build`, `rosdep`

**프로젝트 (src/에 패키지로 추가)**
- `turtlesim`을 원/사각형/임의 좌표로 보내는 액션 서버(C++)
- `gz_sim_check`의 odometry를 구독해서 이동거리를 계산·퍼블리시하는 노드
- 주행 데이터를 `ros2 bag`으로 녹화 → 재생해서 RViz2로 확인

**완료 기준**
- [ ] 토픽/서비스/액션의 차이와 언제 쓰는지 설명 가능
- [ ] TF 트리(`map → odom → base_link → sensor`)를 그리고 설명 가능
- [ ] C++ 노드를 직접 작성·빌드·launch 가능

### [3] 나만의 로봇 시뮬레이션 (4~6주)
**배울 것**
- **URDF/xacro**로 로봇 모델링 (링크, 조인트, 관성, 충돌)
- Gazebo 센서: **2D LiDAR, 카메라, 깊이 카메라, IMU** (← GPU 렌더링이 실제로 필요한 부분)
- `ros_gz_bridge`로 센서 토픽 연결, `robot_state_publisher`
- **ros2_control** + `gz_ros2_control`: 컨트롤러 구조, `diff_drive_controller`

**프로젝트**
- 직접 설계한 차동구동 로봇(LiDAR + 카메라 + IMU)을 Gazebo에 띄우고 키보드(`teleop_twist_keyboard`)로 조종, RViz2에 센서 데이터 표시

**완료 기준**
- [ ] 내 로봇 URDF로 Gazebo + RViz2 동시 실행
- [ ] ros2_control 컨트롤러 구조(Controller Manager / Hardware Interface) 설명 가능
- [ ] (권장) 이 시점에 Jazzy + Harmonic으로 이전

### [4A] 자율주행 / Navigation (6~8주)
**배울 것**
- SLAM: `slam_toolbox`로 지도 작성
- 측위: AMCL, `robot_localization`(EKF로 휠 오도메트리 + IMU 융합)
- **Nav2**: 글로벌/로컬 플래너, 코스트맵, Behavior Tree, Waypoint
- 이론: 확률 로보틱스(베이즈 필터, 칼만 필터, 파티클 필터)

**프로젝트**
- [3]의 로봇으로 창고형 월드 SLAM → 지도 저장 → Nav2로 여러 웨이포인트 순회
- 동적 장애물(움직이는 물체)을 피하는 데모 영상

**완료 기준**
- [ ] 칼만 필터를 1D 예제로 직접 구현
- [ ] Nav2 파라미터(코스트맵 inflation, 컨트롤러)를 바꾸며 동작 차이를 설명 가능

### [4B] 매니퓰레이션 (6~8주)
**배울 것**
- 정/역기구학, 자코비안, 궤적 생성
- **MoveIt 2**: Setup Assistant, 플래닝, 충돌 회피, MoveIt Task Constructor
- 그리퍼 제어, 파지(grasp) 기초

**프로젝트**
- 6축 로봇팔(예: UR, Panda 공개 모델)로 Gazebo에서 Pick & Place
- 카메라로 물체 위치를 인식해서 집는 데까지 연결 (→ 4C와 결합)

**완료 기준**
- [ ] 2링크 평면 팔의 정/역기구학을 손으로 풀고 코드로 검증
- [ ] MoveIt 2로 충돌 회피 경로 생성 데모

### [4C] 인지 / Perception (6~8주, GPU 활용)
**배울 것**
- OpenCV: 캘리브레이션, ArUco 마커, 특징점
- 포인트클라우드: PCL 또는 Open3D, 평면 분할, 클러스터링
- 딥러닝 추론: 물체 검출(YOLO 계열), 세그멘테이션, **CUDA/TensorRT로 GPU 가속**
- `cv_bridge`, `image_transport`

**프로젝트**
- Gazebo 카메라 영상에 실시간 물체 검출 → 검출 결과를 3D 위치로 변환해 TF로 퍼블리시
- `nvidia-smi`로 CPU 추론과 GPU 추론 속도 비교표 작성

**완료 기준**
- [ ] 카메라 내부/외부 파라미터 설명 가능
- [ ] 2D 검출 결과 + 깊이 → 3D 좌표 변환 구현

> **추천:** 4A·4B·4C 중 **하나를 주 전공**으로 깊게, 나머지는 기본 데모 수준으로. 처음엔 4A(자율주행)가 진입이 쉽고 채용 수요도 많습니다.

### [5] 로봇 학습 (6~8주, GPU가 가장 빛나는 단계)
**배울 것**
- 강화학습 기초(PPO), 시뮬레이터 병렬화
- 시뮬레이터: **MuJoCo**(가볍고 표준), **NVIDIA Isaac Sim / Isaac Lab**(RTX 필요, 12GB VRAM이면 소~중형 씬 가능)
- 모방학습: 텔레오퍼레이션 데이터 수집 → 정책 학습 (예: Hugging Face LeRobot)
- Sim-to-Real 개념: 도메인 랜덤화

**프로젝트**
- MuJoCo 또는 Isaac Lab에서 4족/팔 로봇 강화학습 → 학습 곡선 + 영상
- 학습된 정책을 ROS 2 노드로 감싸서 Gazebo 로봇에 적용

**완료 기준**
- [ ] 보상 설계를 바꿔 가며 결과 차이를 분석한 기록
- [ ] 학습 체크포인트를 GitHub Release 또는 외부 스토리지에 보관 (인스턴스 삭제 대비)

### [6] 실물 하드웨어 (병행 가능, 예산에 맞춰)
시뮬레이션만으로는 부족한 감각(노이즈, 지연, 배터리, 기구 공차)을 얻는 단계.

**배울 것**
- 마이크로컨트롤러(ESP32/STM32), 모터 드라이버, 엔코더, PWM, 시리얼 통신
- **micro-ROS**: MCU를 ROS 2 네트워크에 연결
- ros2_control **하드웨어 인터페이스** 직접 작성 (시뮬 ↔ 실물 전환이 코드 변경 없이 되게)
- 임베디드 리눅스: Raspberry Pi / Jetson

**저렴한 시작 옵션**
- 바퀴 로봇 키트 + Raspberry Pi + 저가 2D LiDAR
- 저가 오픈소스 로봇팔(예: SO-100 계열, LeRobot 호환)
- 예산이 넉넉하면 TurtleBot 4

**완료 기준**
- [ ] 같은 launch 파일로 시뮬/실물 전환
- [ ] 실물에서 SLAM 또는 Pick & Place 데모 영상

### [7] 엔지니어링 역량 (전 단계에 걸쳐 습관화)
- 테스트: `gtest`, `pytest`, `launch_testing`
- **CI**: GitHub Actions로 push마다 `colcon build && colcon test`
- **Docker**: 개발 환경 이미지화 (→ Vast.ai 재설치 시간 단축에도 직결)
- 디버깅/관측: `ros2 bag`, Foxglove, `gdb`, 로그 레벨
- 코드 품질: `ament_lint`, clang-format, 코드 리뷰(PR 셀프 리뷰라도)

**완료 기준**
- [ ] 이 저장소에 CI 배지 달기
- [ ] Docker 이미지 하나로 어떤 GPU 서버에서도 5분 안에 실습 시작

### [8] 포트폴리오 & 취업
- **대표 프로젝트 2~3개**: 각각 README(문제 → 접근 → 결과 → 한계), 데모 영상(GIF/YouTube), 실행 방법
- 기술 블로그: 단계별로 막혔던 문제와 해결 과정 기록 (오늘의 llvmpipe/EGL 분석 같은 글이 좋은 소재)
- 오픈소스 기여: Nav2, MoveIt, ros_gz 등의 문서 수정·버그 리포트·작은 PR부터
- 대회/커뮤니티: 로보틱스 대회, ROS 커뮤니티 밋업, 해커톤
- 직무별 강조점
  | 직무 | 강조할 것 |
  |---|---|
  | 자율주행/모바일 로봇 | Nav2, SLAM, 센서 융합, C++ |
  | 매니퓰레이션 | 기구학, MoveIt 2, 파지, 인지 연동 |
  | 로봇 인지 | 딥러닝, 3D 비전, GPU 최적화 |
  | 로봇 학습 | RL/IL, 시뮬레이터, PyTorch, Sim-to-Real |
  | 로봇 SW 플랫폼 | ROS 2 내부 구조, DDS/QoS, 성능, CI/Docker |
  | 임베디드/제어 | MCU, RTOS, 모터 제어, micro-ROS |

---

## 3. Vast.ai 비용 절약 작업 방식

| 작업 | 어디서 |
|---|---|
| C++/Python 공부, ROS 2 노드 코딩, 단위 테스트 | 로컬 PC(WSL2/Docker) 또는 저렴한 CPU 인스턴스. GPU 불필요 |
| Gazebo 센서 시뮬, RViz2, 딥러닝 추론, RL 학습 | GPU 인스턴스 |

**세션 루틴**
1. 시작: `git clone` → `./setup.sh` → `source env.sh` (나중엔 Docker 이미지로 단축)
2. 작업 중: 작은 단위로 자주 `git commit && git push`
3. 종료 전: push 확인 (`git status -sb`가 `main...origin/main`이면 OK) → bag 파일·모델 가중치는 외부 스토리지로 → 인스턴스 삭제
4. 오늘 한 것/다음 할 것을 `LOG.md`에 한 줄씩 기록

> 큰 파일(bag, 가중치)은 Git에 올리지 말고 Git LFS, Hugging Face Hub, 클라우드 스토리지 등을 활용.

---

## 4. 추천 학습 자료

- **공식 문서:** [ROS 2 Docs](https://docs.ros.org), [Gazebo Docs](https://gazebosim.org/docs), [Nav2](https://docs.nav2.org), [MoveIt 2](https://moveit.picknik.ai), [ros2_control](https://control.ros.org)
- **교재:**
  - *Modern Robotics* (Lynch & Park): 기구학/동역학. 무료 PDF와 강의 영상 있음
  - *Probabilistic Robotics* (Thrun 외): SLAM/측위 이론
- **영상:** Articulated Robotics (YouTube): ROS 2로 로봇 직접 만들기 시리즈
- **커뮤니티:** [Robotics Stack Exchange](https://robotics.stackexchange.com), [ROS Discourse](https://discourse.openrobotics.org)

---

## 5. 진행 체크리스트

- [x] 실습 환경 구축 (2026-12-02)
- [ ] [1] 기초 체력
- [ ] [2] ROS 2 핵심
- [ ] [3] 나만의 로봇 시뮬레이션 (+ Jazzy/Harmonic 이전)
- [ ] [4] 전공 선택: ☐ Navigation ☐ Manipulation ☐ Perception
- [ ] [5] 로봇 학습
- [ ] [6] 실물 하드웨어
- [ ] [7] CI + Docker
- [ ] [8] 대표 프로젝트 2~3개 + 블로그
