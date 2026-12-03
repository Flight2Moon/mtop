<div align="center">

# mtop (`metal-top`)

**Real-time Apple Silicon GPU, unified memory, temperature, and fan monitor for macOS.**

[![PyPI version](https://img.shields.io/pypi/v/metal-top?color=2f81f7&label=PyPI)](https://pypi.org/project/metal-top/)
[![macOS](https://img.shields.io/badge/macOS-11%2B%20Universal2-000000?logo=apple&logoColor=white)](https://github.com/Flight2Moon/mtop/releases)
[![Build and publish](https://github.com/Flight2Moon/mtop/actions/workflows/release.yml/badge.svg)](https://github.com/Flight2Moon/mtop/actions/workflows/release.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3%2B-3fb950)](LICENSE)

<br />

<img src="https://raw.githubusercontent.com/Flight2Moon/mtop/main/docs/images/tui-live.png" alt="mtop live Apple Silicon GPU dashboard" width="900" />

</div>

---

## Highlights

- **Zero `sudo` required** — reads Metal, IOReport, AppleSMC, and IOHID telemetry directly from user space.
- **Native macOS `universal2` binary** — runs on Apple Silicon (`arm64`) and Intel (`x86_64`) Macs on macOS 11+ with no Python, PyTorch, or Homebrew runtime dependencies.
- **Familiar `nvtop` terminal UI** — real-time utilization charts, unified memory meters, process list, sorting, signaling, and persistent config.
- **IOHID temperature fallback** — falls back to `GPU MTR Temp Sensor` via IOHID when AppleSMC GPU sensors are unavailable.
- **Script-friendly JSON output** — capture one-shot snapshots (`--snapshot`) or continuous JSON streams (`--loop`).

---

## Installation

All installation methods provide **`metal-top`**, **`mps-top`**, and **`mtop`** commands.

### pip (PyPI)

```sh
pip install metal-top
metal-top   # or: mps-top / mtop
```

> **Note:** `pip install mtop` installs an unrelated MongoDB monitor. Use `pip install metal-top` for this tool (use a separate virtual environment if you need both installed).

### Homebrew

```sh
brew install Flight2Moon/tap/mps-top
# or: brew install Flight2Moon/tap/metal-top
```

If Homebrew prompts to trust the third-party tap on first install:

```sh
brew trust flight2moon/tap
brew install Flight2Moon/tap/mps-top
```

### Prebuilt Wheel (GitHub Releases)

Download the macOS `universal2` wheel from [GitHub Releases](https://github.com/Flight2Moon/mtop/releases) — no compiler required:

```sh
python -m pip install ./metal_top-0.1.1-py3-none-macosx_11_0_universal2.whl
```

### Build from Source

Requires macOS and Xcode Command Line Tools:

```sh
git clone https://github.com/Flight2Moon/mtop.git
cd mtop
python3 -m venv .venv
source .venv/bin/activate
python -m pip install .
```

---

## Screenshots

### Interactive Setup (`F2`)

Customize update interval, colors, chart series, and process columns live, then press `F12` to persist to `~/.config/mtop/interface.ini`.

<p align="center">
  <img src="https://raw.githubusercontent.com/Flight2Moon/mtop/main/docs/images/tui-setup.png" alt="mtop interactive setup menu" width="900" />
</p>

### JSON Snapshot & Scripting (`--snapshot`)

Export structured per-GPU and per-process telemetry for logging, dashboards, or benchmarking pipelines.

<p align="center">
  <img src="https://raw.githubusercontent.com/Flight2Moon/mtop/main/docs/images/cli-snapshot.png" alt="mtop JSON snapshot output" width="840" />
</p>

---

## Usage

```sh
metal-top                 # Launch interactive dashboard (also: mps-top, mtop)
metal-top -d 5            # Refresh every 0.5 seconds
metal-top -M              # Show system memory view
metal-top --snapshot      # Print a single JSON telemetry snapshot
metal-top --loop -d 10    # Stream JSON arrays every 1.0 second
metal-top --help          # Show all CLI flags
```

### Keybindings

| Key | Action |
| --- | --- |
| `F2` | Open interactive setup (devices, charts, process columns, interval) |
| `F6` | Choose process sort column |
| `F9` | Send a signal to the selected process |
| `F12` | Save current layout & preferences |
| `q` / `F10` | Quit |

> On Macs where top-row keys control brightness/volume by default, hold **`Fn`** with the function key.
> Configuration is stored at `~/.config/mtop/interface.ini` (override via `XDG_CONFIG_HOME` or `--config-file`).

---

## Metrics & Compatibility

| Metric | Description |
| --- | --- |
| **GPU** | Device-wide GPU utilization reported by the macOS graphics driver (PyTorch MPS, Metal apps, WindowServer compositing). |
| **MEM** | GPU-allocated unified memory vs. total physical RAM. Use `-M` to switch to the system memory view. |
| **TEMP** | Mean of valid AppleSMC GPU temperature sensors (°C), falling back to `GPU MTR Temp Sensor` via IOHID if unavailable. |
| **FAN** | Current RPM of the fastest chassis fan. Distinguishes an idle `0 RPM` fan from fanless Macs (`N/A`). |
| **Processes** | Active GPU clients and PIDs exposed by the driver, with per-process GPU usage calculated from consecutive GPU-time samples when available. |

- **Targets:** macOS 11.0+ (`universal2`: Apple Silicon `arm64` & Intel `x86_64`), Python 3.8+ for wheel installation.
- **Dynamic discovery:** GPUs and sensors are detected at runtime across M-series generations. Available power, clock, temperature, and fan counters vary by hardware and macOS version.
- **Headless / sandboxed environments:** If Metal device access is restricted (e.g., inside a VM or sandbox), `mtop` prints a clear error message and exits cleanly.

---

## Development & Testing

### Build Release Distributions

```sh
python -m pip install build
MACOSX_DEPLOYMENT_TARGET=11.0 ARCHFLAGS="-arch arm64 -arch x86_64" python -m build
```

### Run Apple Backend Unit Tests

Requires GoogleTest (`brew install googletest`):

```sh
cmake -S . -B build -DMTOP_BUILD_TESTS=ON
cmake --build build
ctest --test-dir build --output-on-failure
```

---

## Credits & License

`mtop` packages the macOS monitoring backend and ncurses interface of [nvtop](https://github.com/Syllo/nvtop) with macOS wheel packaging, IOHID temperature fallback, and Apple Silicon telemetry refinements.

- Upstream commit, copyright attributions, and modifications: [NOTICE](NOTICE)
- Full license text (GPL-3.0-or-later): [LICENSE](LICENSE)
