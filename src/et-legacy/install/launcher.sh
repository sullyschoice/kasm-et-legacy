#!/usr/bin/env bash
# Starts ET: Legacy. The original game data may not be bundled with other software, so it is
# downloaded to the user's profile on first start, after they accept its license.
export GSK_RENDERER=cairo
TITLE="ET: Legacy"
DATA="$HOME/.etlegacy/etmain"
MIRROR=${ET_DATA_MIRROR:-https://mirror.etlegacy.com/etmain}
declare -A SUMS=(
    [pak0.pk3]=712966b20e06523fe81419516500e499c86b2b4fec823856ddbd333fcb3d26e5
    [pak1.pk3]=5610fd749024405b4425a7ce6397e58187b941d22092ef11d4844b427df53e5d
    [pak2.pk3]=a48ab749a1a12ab4d9137286b1f23d642c29da59845b2bafc8f64e052cf06f3e
)

have_data() {
    local f
    for f in "${!SUMS[@]}"; do [ -s "$DATA/$f" ] || return 1; done
}

# Files only get their final name once the checksum matches
download_data() {
    local f
    mkdir -p "$DATA"
    for f in pak1.pk3 pak2.pk3 pak0.pk3; do
        [ -s "$DATA/$f" ] && continue
        curl -fsSL --retry 3 --connect-timeout 20 --speed-limit 10000 --speed-time 30 --retry-all-errors -o "$DATA/$f.part" "$MIRROR/$f" || return 1
        echo "${SUMS[$f]}  $DATA/$f.part" | sha256sum -c --quiet - || { rm -f "$DATA/$f.part"; return 1; }
        mv "$DATA/$f.part" "$DATA/$f"
    done
}

if ! have_data; then
    zenity --text-info --title "Wolfenstein: Enemy Territory license" --width 800 --height 600 \
        --filename /opt/etlegacy/EULA_Wolfenstein_Enemy_Territory.txt \
        --checkbox "I accept this license. Download the game data (230 MB)." || exit 0
    download_data > /tmp/etlegacy-download.log 2>&1 &
    PID=$!
    # The dialog closes by itself when the download ends
    while kill -0 $PID 2> /dev/null; do echo "#Downloading the game data..."; sleep 1; done \
        | zenity --progress --pulsate --auto-close --no-cancel --title "$TITLE" --width 420
    if ! wait $PID; then
        zenity --error --title "$TITLE" --width 420 --text "The game data could not be downloaded. Check the internet connection and try again."
        exit 1
    fi
fi

cd /opt/etlegacy
ARGS=(+set fs_basepath /opt/etlegacy)
# First start: a borderless window at the size of the session. After that the player's own
# settings apply. The game's own fullscreen mode minimizes itself whenever it loses focus.
if [ ! -f "$HOME/.etlegacy/legacy/etconfig.cfg" ]; then
    ARGS+=(+set r_fullscreen 0 +set r_noborder 1 +set r_mode -2)
fi
ARGS+=("$@")

# Let the window cover the taskbar. The game recreates its window while starting, so keep checking.
(
    for _ in $(seq 30); do
        sleep 1
        xprop -name "ET Legacy" _NET_WM_STATE 2> /dev/null | grep -q FULLSCREEN \
            || wmctrl -F -r "ET Legacy" -b add,fullscreen 2> /dev/null
    done
) &

if [ -f /opt/VirtualGL/bin/vglrun ] && [ -n "${KASM_EGL_CARD}" ] && [ -n "${KASM_RENDERD}" ] && [ -O "${KASM_RENDERD}" ] && [ -O "${KASM_EGL_CARD}" ]; then
    echo "Starting ET: Legacy with GPU acceleration on EGL device ${KASM_EGL_CARD}"
    exec vglrun -d "${KASM_EGL_CARD}" /opt/etlegacy/etl.x86_64 "${ARGS[@]}"
fi
echo "Starting ET: Legacy with software rendering"
exec /opt/etlegacy/etl.x86_64 "${ARGS[@]}"
