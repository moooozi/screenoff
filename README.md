# Screen Off

A Windows system tray application that allows you to quickly disable/enable secondary monitors with a single click or keyboard shortcut.

## Features

- **System Tray Icon**: Easily accessible from the Windows system tray
- **Double Left Click**: Toggle secondary monitors on/off
- **Right Click**: Configure which monitors are considered "secondary" and startup behavior
- **Keyboard Shortcut**: Press `Ctrl + Alt + T` to toggle monitors from anywhere

## Installation
Download the latest release from the [Releases](https://github.com/moooozi/screenoff/releases/) page.
Setup installs ScreenOff for your account by default. Turn on **Install for all users** to install in Program Files with administrator permission. If Setup finds one existing installation, it opens maintenance directly. Close ScreenOff from the system tray before updating.

## Usage

1. **Configure secondary monitors**:
   - Right-click the tray icon
   - Select which monitors you want to toggle (checked monitors will be disabled/enabled)
   - By default, all non-primary monitors will be toggled

2. **Toggle monitors**:
   - Double left-click the tray icon, OR
   - Press `Ctrl + Alt + T`


## Build
Build the executable with `cargo build --release --locked`.

Build the Windows installer with stock Unicode NSIS 3, Python 3.11+, Git, Rust, and the Visual Studio C++ build tools:

```powershell
rustup target add x86_64-pc-windows-msvc
python packaging/nsis/build.py
```

The installer build fetches a pinned [NSIS Kit](https://github.com/moooozi/nsis-kit) revision and verifies the DLL from its matching GitHub Actions release. It writes `ScreenOff-Setup-<version>.exe` to the repository root.


## License
This project is licensed under the GPL-3.0-or-later License.
