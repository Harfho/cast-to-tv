#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"

if command -v apt-get >/dev/null 2>&1; then
    PKGS="python3 python3-tk xserver-xephyr xfwm4 tint2 xdotool wmctrl ffmpeg vlc pulseaudio-utils x11-utils x11-xserver-utils"
    echo "Debian/Ubuntu detected. Installing packages..."
    sudo apt-get update
    sudo apt-get install -y $PKGS
elif command -v dnf >/dev/null 2>&1; then
    PKGS="python3 python3-tkinter xorg-x11-server-Xephyr xfwm4 tint2 xdotool wmctrl ffmpeg vlc pulseaudio-utils xorg-x11-utils xorg-x11-server-utils"
    echo "Fedora detected. Installing packages..."
    sudo dnf install -y $PKGS
else
    echo "No supported package manager found (apt or dnf)."
    echo "Install these packages by hand: python3 python3-tk (or python3-tkinter), Xephyr, xfwm4, tint2, xdotool, wmctrl, ffmpeg, vlc, pulseaudio-utils, x11-utils/xorg-x11-utils, x11-xserver-utils/xorg-x11-server-utils"
    exit 1
fi

mkdir -p "$BIN_DIR"
cp "$SCRIPT_DIR"/bin/* "$BIN_DIR"/
chmod +x "$BIN_DIR"/dlna-* "$BIN_DIR"/vlc-cast* "$BIN_DIR"/dlna-diagnose

# install app icons
ICON_SRC="$SCRIPT_DIR/assets"
if [ -d "$ICON_SRC" ]; then
    for s in 32 48 64 128 256; do
        d="$HOME/.local/share/icons/hicolor/${s}x${s}/apps"
        mkdir -p "$d"
        cp "$ICON_SRC/cast-to-tv-${s}.png" "$d/cast-to-tv.png"
    done
    mkdir -p "$HOME/.local/share/pixmaps"
    cp "$ICON_SRC/cast-to-tv-256.png" "$HOME/.local/share/pixmaps/cast-to-tv.png"
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
    fi
fi

# desktop entry (optional)
APPS_DIR="$HOME/.local/share/applications"
mkdir -p "$APPS_DIR"
cp "$SCRIPT_DIR"/dlna-ui.desktop "$APPS_DIR"/
chmod +x "$APPS_DIR"/dlna-ui.desktop 2>/dev/null || true

# desktop shortcut on the user's Desktop, if it exists
if [ -d "$HOME/Desktop" ]; then
    cp "$SCRIPT_DIR"/dlna-ui.desktop "$HOME/Desktop"/
    chmod +x "$HOME/Desktop"/dlna-ui.desktop
fi

echo "Installed tools to $BIN_DIR"
echo "Make sure $BIN_DIR is in your PATH."
echo "Example: export PATH=\"\$HOME/.local/bin:\$PATH\""