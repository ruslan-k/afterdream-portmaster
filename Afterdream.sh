#!/bin/bash
# PORTMASTER: afterdream.zip, Afterdream.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$HOME/.config/PortMaster/" ]; then
  controlfolder="$HOME/.config/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

[ -f "$controlfolder/control.txt" ] && source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
type get_controls >/dev/null 2>&1 && get_controls

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
if [ -d "$SCRIPT_DIR/afterdream" ]; then
  GAMEDIR="$SCRIPT_DIR/afterdream"
else
  GAMEDIR="/${directory:-roms}/ports/afterdream"
fi
cd "$GAMEDIR" || exit 1

mv -f "$GAMEDIR/log.txt" "$GAMEDIR/log.prev.txt" 2>/dev/null
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

echo "Afterdream (Native ARM64 / KlikCore 2): ${CFW_NAME:-linux} on ${DEVICE_NAME:-$(uname -n)} (${DEVICE_ARCH:-$(uname -m)}), ${DISPLAY_WIDTH:-?}x${DISPLAY_HEIGHT:-?}, RAM $(awk '/MemTotal/{print int($2/1024)" MB"}' /proc/meminfo)"

if [ "$(uname -m)" != aarch64 ]; then
  type pm_message >/dev/null 2>&1 && pm_message "Afterdream requires a 64-bit ARM (aarch64) system (this one: $(uname -m))."
  sleep 8
  type pm_finish >/dev/null 2>&1 && pm_finish
  exit 1
fi

GAME_EXE=""
if [ -f "$GAMEDIR/gamedata/afterdream_gog.exe" ]; then
  GAME_EXE="$GAMEDIR/gamedata/afterdream_gog.exe"
else
  for f in "$GAMEDIR"/gamedata/*afterdream*.exe "$GAMEDIR"/gamedata/*.exe; do
    if [ -f "$f" ]; then
      GAME_EXE="$f"
      break
    fi
  done
fi

if [ -z "$GAME_EXE" ] || [ ! -f "$GAMEDIR/bin/klikcore.aarch64" ]; then
  echo "ERROR: Missing game executable in $GAMEDIR/gamedata/ (expected afterdream_gog.exe) or runtime binary."
  type pm_message >/dev/null 2>&1 && pm_message "Missing afterdream_gog.exe in $GAMEDIR/gamedata/.\nPlease copy afterdream_gog.exe from your GOG installation."
  sleep 8
  type pm_finish >/dev/null 2>&1 && pm_finish
  exit 1
fi

mkdir -p "$GAMEDIR/saves"
chmod +x "$GAMEDIR/bin/klikcore.aarch64"

export KLIKCORE_MAX_FPS=60
export KLIKCORE_HOTKEY_EXIT=1
[ -f "$GAMEDIR/no_crt" ] && export KLIKCORE_NO_CRT=1

"$GAMEDIR/bin/klikcore.aarch64" --fullscreen --save-dir "$GAMEDIR/saves" "$GAME_EXE"
RET=$?
echo "Afterdream exited with status $RET"

type pm_finish >/dev/null 2>&1 && pm_finish
exit $RET
