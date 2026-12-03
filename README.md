# mtop

Apple Silicon Mac에서 GPU 사용률, Metal 메모리 할당량, GPU 온도와 팬 회전수를 실시간으로 보는 터미널 도구입니다. nvtop의 ncurses 화면과 Apple 백엔드를 함께 빌드하므로 그래프, 프로세스 목록, 정렬, 신호 전송, 설정 및 JSON 출력이 같은 방식으로 동작합니다.

## 설치

### pip (PyPI)

```sh
pip install metal-top
metal-top   # 또는 mps-top / mtop
```

### Homebrew

```sh
brew install Flight2Moon/tap/mps-top
metal-top   # 또는 mps-top / mtop
```

### GitHub 릴리스에서 직접 설치

GitHub 릴리스에서 wheel을 내려받으면 컴파일러 없이 설치할 수 있습니다. [릴리스와 설치 파일](https://github.com/Flight2Moon/mtop/releases)

```sh
python -m pip install ./metal_top-0.1.0-py3-none-macosx_11_0_universal2.whl
metal-top   # 또는 mps-top / mtop
```

### 소스에서 빌드

이 저장소에서 빌드하려면 macOS와 Xcode Command Line Tools가 필요합니다. 가상환경에 설치하면 바로 실행할 수 있습니다.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
metal-top   # 또는 mps-top / mtop
```

설치 시 `metal-top`, `mps-top`, `mtop` 세 명령어가 모두 제공됩니다. (`pip install mtop`은 기존 MongoDB 모니터를 설치하므로 `pip install metal-top`을 사용하세요. 두 패키지가 `mtop` 명령어를 공유할 수 있어 함께 쓸 경우 별도 가상환경을 권장합니다.) [기존 PyPI 프로젝트](https://pypi.org/project/mtop/)

## 사용법

```sh
mps-top                 # 실시간 화면 (mtop으로도 실행 가능)
mps-top -d 5            # 0.5초마다 화면 갱신
mps-top --snapshot      # GPU별 JSON 스냅샷 1회
mps-top --loop -d 10    # 1초마다 JSON 배열 출력
mps-top --help          # 전체 명령행 옵션
```

| 키 | 동작 |
| --- | --- |
| F2 | 장치, 그래프, 프로세스 열 및 표시 설정 |
| F6 | 프로세스 정렬 기준 선택 |
| F9 | 선택한 프로세스에 보낼 신호 선택 |
| F12 | 설정 저장 |
| q / F10 | 종료 |

Mac의 상단 키가 밝기·음량 키로 설정되어 있으면 Fn 키와 함께 누르세요. 기본 설정 파일은 `~/.config/mtop/interface.ini`입니다. `XDG_CONFIG_HOME` 또는 `--config-file`로 위치를 지정할 수 있습니다.

## 수치 해석과 호환성

| 화면 | 측정값 |
| --- | --- |
| GPU | macOS 그래픽 드라이버가 보고한 장치 전체 사용률. PyTorch MPS, 다른 Metal 앱, 화면 합성 작업을 포함합니다. |
| MEM | GPU가 할당한 통합 메모리와 Mac의 전체 물리 메모리. `-M`은 시스템 메모리 보기로 전환합니다. |
| TEMP | AppleSMC가 보고하는 GPU 온도 센서의 유효값 평균(°C). 읽을 수 없으면 GPU 이름이 붙은 HID 온도 센서를 사용합니다. |
| FAN | 본체의 팬 중 가장 빠른 팬의 현재 RPM. 정지한 팬에서 읽은 0 RPM과 팬이 없거나 조회할 수 없는 경우의 N/A를 구분합니다. |
| 프로세스 | 드라이버가 공개하는 GPU 클라이언트와 PID. GPU 시간 카운터가 있으면 연속 샘플로 프로세스별 사용률을 계산합니다. |

릴리스 wheel은 macOS 11 이상을 대상으로 하는 universal2 실행 파일입니다. Python 3.8 이상에서 설치할 수 있으며, 실행 중에는 Python, PyTorch, Homebrew, 관리자 권한이 필요하지 않습니다. GPU와 센서는 실행 시 검색하므로 M 칩 세대별 설치 파일을 선택할 필요가 없습니다. 전력·클럭·온도·팬은 하드웨어와 macOS가 공개하는 카운터에 따라 달라지며, 모든 조합에서의 실측은 검증되지 않았습니다. 샌드박스 또는 가상 머신에서 Metal 장치에 접근할 수 없으면 `mtop`이 원인을 출력하고 종료합니다. [nvtop의 Apple 지원 범위](https://github.com/Syllo/nvtop#apple)

## 빌드 및 배포

```sh
python -m pip install build
MACOSX_DEPLOYMENT_TARGET=11.0 ARCHFLAGS="-arch arm64 -arch x86_64" python -m build
```

`dist/`에 설치용 wheel과 해당 버전의 전체 소스 배포본이 생성됩니다. Apple 백엔드 테스트는 GoogleTest가 설치된 Mac에서 `cmake -S . -B build -DMTOP_BUILD_TESTS=ON`, `cmake --build build`, `ctest --test-dir build --output-on-failure` 순서로 실행합니다.

첫 PyPI 배포에는 프로젝트 소유자의 Trusted Publisher 연결이 필요합니다. PyPI에서 패키지명 `metal-top`, GitHub 소유자 `Flight2Moon`, 저장소명 `mtop`, 워크플로 파일 `release.yml`, 환경 `pypi`를 등록하세요. 이후 `pyproject.toml` 버전과 일치하는 태그(예: `v0.1.0`)를 푸시하거나 GitHub Actions의 **Build and publish mtop → Run workflow**에서 `main`을 선택하면, 워크플로가 테스트를 실행하고 검증된 동일한 파일을 GitHub Releases와 PyPI에 배포합니다. [PyPI Trusted Publishing 설정](https://docs.pypi.org/trusted-publishers/creating-a-project-through-oidc/)

nvtop 원본 커밋, 저작권과 변경 사항은 [NOTICE](NOTICE)에, GPL 전문은 [LICENSE](LICENSE)에 있습니다.
