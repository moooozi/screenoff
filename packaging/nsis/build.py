"""Build ScreenOff and package it with the pinned NSIS Kit."""

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.error import URLError
from urllib.request import urlopen


PACKAGING = Path(__file__).resolve().parent
ROOT = PACKAGING.parent.parent
TOOLKIT_REPOSITORY = "https://github.com/moooozi/nsis-kit"
TOOLKIT_REVISION = "4eed7599ee3705b537da54ac1d93db6b276d4d5c"
TARGET = "x86_64-pc-windows-msvc"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, help="Override the installer output path")
    args = parser.parse_args()
    metadata = json.loads(subprocess.check_output(
        ["cargo", "metadata", "--locked", "--no-deps", "--format-version", "1"],
        cwd=ROOT, text=True,
    ))
    package = next(package for package in metadata["packages"] if package["name"] == "screenoff")
    version = package["version"]
    output = args.output.resolve() if args.output else ROOT / f"ScreenOff-Setup-{version}.exe"
    target_dir = Path(metadata["target_directory"])
    subprocess.run(
        ["cargo", "build", "--release", "--locked", "--target", TARGET],
        cwd=ROOT, check=True,
    )
    with TemporaryDirectory(prefix="screenoff-nsis-") as temporary:
        toolkit = Path(temporary)
        for args in (
            ["init", "--quiet"],
            ["fetch", "--quiet", "--depth=1", f"{TOOLKIT_REPOSITORY}.git", TOOLKIT_REVISION],
            ["checkout", "--quiet", "--detach", TOOLKIT_REVISION],
        ):
            subprocess.run(["git", *args], cwd=toolkit, check=True)
        artifact = toolkit / "release-dll"
        artifact.mkdir()
        release = f"{TOOLKIT_REPOSITORY}/releases/download/dll-{TOOLKIT_REVISION}"
        for name in ("native_nsis_ui.dll", "plugin.json"):
            try:
                with (
                    urlopen(f"{release}/{name}", timeout=60) as response,
                    (artifact / name).open("wb") as file,
                ):
                    shutil.copyfileobj(response, file)
            except URLError as error:
                raise SystemExit(f"Could not download {name} from {release}: {error}") from error
        subprocess.run(
            [
                sys.executable, str(toolkit / "build.py"),
                "--script", str(PACKAGING / "setup.nsi"),
                "--payload", str(target_dir / TARGET / "release" / "screenoff.exe"),
                "--version", version,
                "--output", str(output),
                "--plugin-artifact", str(artifact),
            ],
            cwd=ROOT, check=True,
            env={**os.environ, "SCREENOFF_NSIS_KIT": str(toolkit)},
        )


if __name__ == "__main__":
    main()
