# Afterdream — Native ARM64 PortMaster Port

Native **ARM64 Linux** PortMaster port for **[Afterdream](https://www.gog.com/en/game/afterdream)** (by Jesse Makkonen), running the **GOG Windows version** (`afterdream_gog.exe`) **100% natively on Wayland / OpenGL ES 2.0** via a customized build of [KlikCore 2](https://github.com/Jackhiles/KlikCore2) — no Wine, no Box64, no DXVK, and no XWayland.

> **No game files included.** You must own a legitimate copy of *Afterdream* (GOG Windows installer `setup_afterdream_*.exe`). No copyrighted game data, executables, or assets are hosted in this repository.

## Verified Performance (Anbernic RG Vita PRO, ROCKNIX)

Tested live on **Anbernic RG Vita PRO** (RK3576, ARM64, Mali-G52, `1920x1080` OLED, ROCKNIX) with all 15 custom shaders and CRT post-processing enabled:

| Scene | Objects / Layers | Verified FPS | RAM (RSS) | Notes |
|---|---|---|---|---|
| `BOOTUP` (Language & Disclaimer) | 52 / 8 | **60 FPS** | ~425 MB | Embedded `Press Start 2P` + `Silver.ttf` (Latin & CJK) |
| `MENU` & `OPTIONS` | 101 / 12 | **60 FPS** | ~513 MB | Glitch, CRT, `blur_mask`, PipeWire audio (`44.1 kHz`) |
| `clifford` (Intro) | 279 / 21 | **60 FPS** | ~544 MB | Bayer `AlphaDither`, native Xbox `(A)` prompts, Pause |
| `world_01` (Room 1) | 829 / 21 | **60 FPS** | ~420 MB | Full color grading, lighting, shadows, dialogue |
| `world_05` (Heavy Garden) | 1,129 / 25 | **58–60 FPS** | ~575 MB | Polaroid camera (`Lens.fx` + `blur_mask.fx`), live Save Point |

- **Startup load time:** ~`220 ms`
- **Audio:** native ALSA / PipeWire (`cpal`, `44100 Hz` stereo Ogg Vorbis)
- **Runtime dynamic dependencies:** `libasound.so.2`, `libudev.so.1`, `libc.so.6`, `libm.so.6`, `libgcc_s.so.1` (Wayland & EGL loaded via `dlopen` — zero desktop `libGL.so` required)

## Quick Installation (Prebuilt Release)

1. Download **`Afterdream-PortMaster-v0.1.2.zip`** from [GitHub Releases](https://github.com/ruslan-k/afterdream-portmaster/releases).
2. Extract it into your device's ports directory (e.g. `/storage/roms/ports/` on ROCKNIX TF2) so you have:
   ```text
   ports/
   ├── Afterdream.sh
   └── afterdream/
       ├── bin/klikcore.aarch64
       ├── gamedata/
       ├── saves/
       ├── port.json
       ├── gameinfo.xml
       └── ...
   ```
3. Extract `afterdream_gog.exe` from your GOG Windows installer (`setup_afterdream_*.exe`) using `innoextract`:
   ```bash
   innoextract setup_afterdream_*.exe
   ```
4. Copy `afterdream_gog.exe` into `ports/afterdream/gamedata/afterdream_gog.exe`.
5. Restart EmulationStation (or refresh the Ports list) and launch **Afterdream**.

## Controls (Native Xbox Gamepad)

*Afterdream* automatically detects the controller through the native `XBOXGamepad` extension and switches on-screen prompts to Xbox button icons.

| Input | Action |
|---|---|
| Left Stick / D-Pad | Move / Navigate menus / Pan camera viewfinder |
| **A** (South) | Interact / Advance dialogue / Take photo / Confirm |
| **B** (East) | Cancel / Close camera / Back |
| **X** (West) | Raise / Lower Polaroid camera |
| **Y** (North) | Hip flash |
| **Start** | Pause / Options menu |
| **Select + Start** | Exit cleanly back to EmulationStation |

## Options & Saves

- **Saves & settings:** stored in `ports/afterdream/saves/appdata/afterdream/` (`savedata.ini` and `settings.ini`).
- **Disable CRT curvature/scanline shader (optional):** create an empty file `ports/afterdream/no_crt` (`KLIKCORE_NO_CRT=1`).
- **Logs:** `ports/afterdream/log.txt` (previous run rotated to `log.prev.txt`).

## What the KlikCore 2 Patch Adds (`patches/klikcore2-afterdream.patch`)

Built against upstream [`Jackhiles/KlikCore2`](https://github.com/Jackhiles/KlikCore2) v2.0.16 (`0d391640dded0d4c19e6558981c0c81fae2164dc`):

- **Fusion 2.5+ Assets & Loader:**
  - Fixes LZ4 `mode 8` sprite decoding with separate 4-byte-aligned alpha planes (`flags::ALPHA`) and opaque BGRX color-key images (all 13,018 sprites).
  - Parses `0x2238` embedded `BinaryFiles` (`PressStart2P-Regular.ttf`, `Silver.ttf`, all `dialogue_*.ini`) and serves them in-memory through `SaveFs` (`BinFileTempName$`, `ExtractBinaryFile` / `ReleaseBinaryFile`).
  - Parses custom shader chunks `0x2243` (`Shaders`), `0x2255` (`ObjectShaders2`), `0x3345` (`FrameLayerEffects`), and `0x3349` (`FrameEffects`).
- **All 15 Custom Shaders Ported to GLSL ES 1.00 (`src/render/shaders.rs`):**
  - Hardware-blended zero-snapshot paths for `LinearDodge.fx`, `LinearDodgeAlpha.fx`, and `screen_alpha.fx`.
  - Background-sampling shaders for `ColorBurn.fx`, `ColorDodge.fx`, `color_dodge_alpha.fx`, `saturation_mask.fx`, `blur_mask.fx`, and `Lens.fx`.
  - Sprite and per-layer/frame shaders for `CharacterColorsNovel.fx`, `BrightnessContrast.fx`, `CS_Glow.fx`, `PixelOutline_with_alpha.fx` (with premultiplied `layer_rt` un-premultiplication), `AlphaDither.fx` (8×8 Bayer matrix), and a Mali-G52-optimized `CRT.fx`.
- **Fusion 2.5+ Runtime & Event Fixes:**
  - Implements `Param 68` fused multi-alterable-value + flag conditions (3,537 occurrences).
  - Implements native `XBOXGamepad.mfx` (`src/runtime/ext/xboxgamepad.rs`), merges multi-device `gilrs` gamepads (for handhelds running InputPlumber / dual-evdev setups), and adds `KLIKCORE_HOTKEY_EXIT=1` (`Select + Start`).
  - Adds `INI++15` `SaveToString$` / `LoadFromString`, `Control X` edge-triggered key press, `kcfile` `NameExists` / `AppDataDirectory$`, `Active/-83` `CompareXScale`, and `KLIKCORE_MAX_FPS=60` tick cap.
  - Fixes `RGB(r,g,b)` channel clamping to `0..=255` (preventing negative color grading channels from wrapping to 236+ in `ColorDodge`), Fusion 2.5+ fused 2-parameter `SetX+SetY` (`num 2`) and `SetY+SetX` (`num 3`) actions (1,406 occurrences covering interaction prompts, brackets/arrows, dynamic lights, puzzles, and camera panning), pre-render `Start of Frame` (tick 0) execution on frame loads (eliminating the brief flash of uninitialized rooms during scene transitions), integer pixel snapping + nearest filtering for embedded pixel fonts, `OR`-demoted triggered events (`OPTIONS` / `Start` pause menu on gamepad), `On group activation` for any event inside a group, post-fastloop `LoopIndex` retention (`NEW GAME` / `CONTINUE` / Save Points), and 1-based `GlobalValueExpression` (`Param 52`) matching `GlobalValue(n)` for lossless 220-variable save/load.
- **Native Wayland + EGL Backend:** prefers `WaylandWithX11Fallback` + `EGLWithGLXFallback` + `ServerOnly` decorations so the game runs directly on Sway/ROCKNIX with zero XWayland overhead.

## Building `klikcore.aarch64` from Source

On an `aarch64` Linux machine (or via cross-compilation targeting `aarch64-unknown-linux-gnu` with `libasound` and `libudev`):

```bash
./build-runtime.sh
```

See [build-runtime.sh](build-runtime.sh) for exact steps (clones `Jackhiles/KlikCore2` at `0d391640`, applies `patches/klikcore2-afterdream.patch`, builds `--release`, and places `klikcore.aarch64` into `afterdream/bin/`).

## License

PortMaster scripts, configs, and original patch contributions in this repository are licensed under the [MIT License](LICENSE). See [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for upstream `KlikCore 2` (`MIT OR Apache-2.0`) and crate licenses.
