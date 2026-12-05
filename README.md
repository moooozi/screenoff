# Screen Off

A Windows system tray application that allows you to quickly disable/enable secondary monitors with a single click or keyboard shortcut.

## Features

- **System Tray Icon**: Easily accessible from the Windows system tray
- **Double Left Click**: Toggle secondary monitors on/off
- **Right Click**: Configure which monitors are considered "secondary" and startup behavior
- **Keyboard Shortcut**: Press `Ctrl + Alt + T` to toggle monitors from anywhere

## Install
Download the latest release from the [Releases](https://github.com/moooozi/screenoff/releases/) page.

## Usage

1. **Configure secondary monitors**:
   - Right-click the tray icon
   - Select which monitors you want to toggle (checked monitors will be disabled/enabled)
   - By default, all non-primary monitors will be toggled

2. **Toggle monitors**:
   - Double left-click the tray icon, OR
   - Press `Ctrl + Alt + T`


## Build
Build the executable with `cargo build --release`.


## Build Installer

The Windows installer uses stock Unicode NSIS 3, Python 3.11+, Git, Rust, the Visual Studio C++ build tools, and ImageMagick 7 (`magick` on PATH).

```powershell
rustup target add x86_64-pc-windows-msvc i686-pc-windows-msvc
python packaging/nsis/build.py
```

The installer build fetches the pinned NSIS Kit release tag and compiles the native UI DLL from that source. It uses ImageMagick to generate the uninstaller icon and writes `ScreenOff-Setup-<version>.exe` to the repository root. [NSIS Kit](https://github.com/moooozi/nsis-kit)


## License
This project is licensed under the GPL-3.0-or-later License.
