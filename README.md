# Cast to TV (DLNA)

Cast files, windows, the full desktop, or an app running on a virtual screen
to a DLNA TV. No root, no Wi-Fi Direct, no Miracast. Linux and X11 only.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Linux%20%2FX11-lightgrey.svg)](#supported-systems)
[![Python](https://img.shields.io/badge/python-3.9%2B-blue.svg)](#requirements)

## Why this is useful

Many TVs support DLNA, but they do not show a laptop screen. Screen
mirroring tools often need Windows, macOS, or special hardware. This project
turns a Linux laptop into a DLNA media source. It sends a live MPEG-TS
stream over HTTP. The TV plays it like a video file. The result is a simple
way to show a movie, a browser, or a full desktop on a big screen.

Use cases:

- Watch a movie from a browser on the TV.
- Show a presentation or a document.
- Mirror a single app window without showing the whole desktop.
- Run an app on a separate virtual screen and cast only that screen.

## Features

- `dlna-cast` casts a local audio or video file, or one X11 window.
- `dlna-screen` casts the whole screen or a region, with optional sound.
- `dlna-virtual` runs any app on a nested X screen and casts that screen.
- `dlna-ui` is a small desktop window with tabs for all of the above.
- Hardware H.264 encoding through VA-API is on by default.
- Automatic fallback to software encoding if hardware fails.
- Profile save and load for repeat setups.
- Optional low latency mode.
- Auto-discovery of the TV on the local network.

## Supported systems

- Linux with an X11 session. Wayland is not supported.
- Tested on Ubuntu and Fedora. Other distros work if the packages exist.
- Windows and macOS are not supported natively. Use a Linux virtual machine
  or WSL2 with an X server. Audio may not work there.

## Wayland

Wayland is not supported. These tools need X11 for window capture, screen
capture, and the nested `Xephyr` screen. On a Wayland session only XWayland
windows would be visible, and full desktop capture would not work.

To use this project on a Wayland desktop, log out and choose an X11 session
(for example "Xfce Session" or "GNOME on Xorg") at the login screen.

Full Wayland support would need a rewrite of screen capture using PipeWire and
the xdg-desktop-portal. That is a large change and is not done yet.

## Wayland support plan

Wayland is not supported today. A future version may support it in stages:

1. Detect the session type and print a clear message.
2. Keep X11 tools working under XWayland for X apps.
3. Replace `x11grab` screen capture with PipeWire and xdg-desktop-portal.
4. Replace window listing and control (`xdotool`, `wmctrl`) with portal APIs.
5. Test on GNOME, KDE, and wlroots-based compositors.

This is a large change. Contributions are welcome.

## Requirements

Python 3.9 or newer. No Python packages are needed (standard library only).

System programs (installed by `install.sh`):

- `Xephyr`, `xfwm4`, `tint2` (virtual screen mode)
- `xdotool`, `wmctrl`, `xdpyinfo`, `xrandr` (window and screen helpers)
- `ffmpeg` (window capture)
- `vlc` / `cvlc` (screen capture)
- `pactl`, `parec` (system sound, from PulseAudio or PipeWire)
- `python3-tk` (for `dlna-ui`)

The laptop and the TV must be on the same local network.

## Install

```sh
git clone https://github.com/Harfho/cast-to-tv.git
cd cast-to-tv
./install.sh
```

The script detects `apt` (Debian/Ubuntu) or `dnf` (Fedora) and installs the
packages. It then copies the tools to `~/.local/bin` and makes them executable.

If your distro is not supported, install the packages listed above by hand and
run:

```sh
cp bin/* ~/.local/bin/
chmod +x ~/.local/bin/dlna-* ~/.local/bin/vlc-cast*
```

Make sure `~/.local/bin` is in your `PATH`.

## TV address

The tools try to find the TV on the network. If that fails, set the TV URL:

```sh
export DLNA_TV="http://192.168.1.5:2870/dmr.xml"
```

Or pass `--tv <url>` to any tool.

## Use

```sh
dlna-ui                       # desktop UI
dlna-screen --audio           # cast full screen with sound
dlna-virtual --app "Firefox" --arg "https://example.com"
```

More examples:

```sh
dlna-screen --region 0,0,1280,720 --fps 24 --audio
dlna-cast --window-title "Movie" --no-audio
dlna-screen --auto-quality --low-latency
```

## Notes

- `dlna-virtual` opens a "TV Screen" window on your desktop. Run the app
  inside it and make the movie full screen there.
- `dlna-screen --caps` lists what the TV can play.
- `dlna-screen --auto-quality` picks a bitrate from the output size.
- `dlna-screen --audio-delay MS` and `--low-latency` tune sound and delay.
- `dlna-screen --follow` re-attaches to a window if it closes.
- Save and load settings with `--save-profile NAME` and `--profile NAME`.
- A taskbar is at the bottom of the virtual screen. If a window is minimized,
  click it there or press Alt+Tab.
- Browser profiles are stored under `~/.config/dlna-virtual/`.
- Logs go to `/tmp/dlna-*.log`.

## Troubleshooting

- No TV found: set `DLNA_TV` or pass `--tv`.
- Black screen: check the ffmpeg log in `/tmp/dlna-screen-vlc.log`.
- Hardware encoding fails: the tool falls back to software automatically.
  Force software with `--no-hw`.
- Mouse stuck in the virtual screen: press Ctrl+Shift to release it.

## Contributing

Issues and pull requests are welcome. Keep changes small and focused.

## License

MIT. See [LICENSE](LICENSE).