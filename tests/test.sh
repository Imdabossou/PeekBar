#!/bin/bash
# Runs PeekBar in a private KWin on a virtual screen, with its own home, bus and runtime folder. Never touches the real desktop.
# Usage: tests/test.sh [steps-file] [build folder]
P=$(dirname "$(realpath "$0")"); T=$(mktemp -d); B=$(realpath "${2:-$P/../build}")
export P B STEPS=${1:-steps} O=$P/out-${1:-steps} HOME=$T/home XDG_RUNTIME_DIR=$T/run
trap 'rm -rf "$T"' EXIT
cd "$P" || exit 1; export THEME=dark OUTPUTS=1 SCALE=1 DESKTOP=
# A steps file can change these with a line such as: #env THEME=light
eval "$(sed -n "s/^#env //p" "$P/$STEPS.sh")"
mkdir -p "$HOME/.config" "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor/scalable/apps" "$O"; mkdir -m700 "$XDG_RUNTIME_DIR"; rm -f "${O:?}"/*
# KWin checks this file before it shows the window list, the same way as on a real install.
sed "s|^Exec=.*|Exec=$B/peekbar|" "$B/peekbar.desktop" >"$HOME/.local/share/applications/peekbar.desktop"
cp "$P/../docs/icon.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/peekbar.svg"
unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME XAUTHORITY
export QT_FORCE_STDERR_LOGGING=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 XDG_MENU_PREFIX=plasma-
printf '[Xwayland]\nXwaylandEisNoPrompt=true\n' >"$HOME/.config/kwinrc"
printf '[Module-kded_plasma_welcome]\nautoload=false\n' >"$HOME/.config/kded6rc"
printf '[General]\nLastSeenVersion=99.0.0\n' >"$HOME/.config/plasma-welcomerc"
# No system bus: nothing in here can reach the real computer's services.
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=$T/no-system-bus
timeout -k 5 "${LIMIT:-90}" dbus-run-session -- kwin_wayland --virtual --xwayland --output-count $OUTPUTS --width $((1280*SCALE)) --height $((800*SCALE)) --no-lockscreen --exit-with-session "bash $P/inner.sh" >"$O/kwin.log" 2>&1
cat "$O/result.log"
! grep -q "^FAIL" "$O/result.log" && grep -q "^ok    no crash" "$O/result.log"
