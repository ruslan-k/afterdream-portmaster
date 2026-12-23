# Afterdream — Native ARM64 PortMaster Port

Runs the **GOG Windows version** of *Afterdream* (by Jesse Makkonen) **100% natively on ARM64 Linux (Wayland / OpenGL ES 2.0)** via a customized build of [KlikCore 2](https://github.com/Jackhiles/KlikCore2) — no Wine, no Box64, no DXVK.

Tested on **Anbernic RG Vita PRO (ROCKNIX, RK3576, Mali-G52, 1080p OLED)** at locked **60 FPS** (~420–575 MB RAM, ~220 ms load time).

## Installation

1. Copy `Afterdream.sh` and the `afterdream/` folder into your ports directory (e.g. `/storage/roms/ports/`).
2. Obtain the GOG Windows installer (`setup_afterdream_*.exe`) and extract `afterdream_gog.exe` (e.g. using `innoextract`).
3. Place `afterdream_gog.exe` into `ports/afterdream/gamedata/afterdream_gog.exe`.
4. Launch **Afterdream** from EmulationStation / Ports.

## Controls (Native Xbox Gamepad)

| Input | Action |
|---|---|
| Left Stick / D-Pad | Move / Navigate menus / Pan camera |
| **A** (South) | Interact / Advance dialogue / Take photo / Confirm |
| **B** (East) | Cancel / Close camera / Back |
| **X** (West) | Raise / Lower Polaroid camera |
| **Y** (North) | Hip flash |
| **Start** | Pause / Options menu |
| **Select + Start** | Exit cleanly back to EmulationStation |

## Options & Saves

- **Saves & settings:** stored in `ports/afterdream/saves/appdata/afterdream/` (`savedata.ini`, `settings.ini`).
- **Disable CRT curvature/scanline shader (optional):** create an empty file `ports/afterdream/no_crt`.
- **Logs:** `ports/afterdream/log.txt`.
