"""Rejouer les scripts compilés de notre APK avec le moteur Godot du poste."""
import os
from pathlib import Path
import re
import subprocess
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'^config/version="([^"]+)"', (ROOT / "project.godot").read_text(), re.M)[1]
APK = ROOT / f"builds/android/Blackout-{VERSION}.apk"
ENGINE = os.environ.get("GODOT", "godot")


def main():
    subprocess.run([ROOT / "tools/check_apk.sh", APK], check=True)
    with tempfile.TemporaryDirectory(dir=APK.parent) as temp:
        with zipfile.ZipFile(APK) as package:
            for name in package.namelist():
                if name.startswith("assets/"):
                    package.extract(name, temp)
        # Seul le pilote provient du dépôt. Les res:// pointent dans l’APK.
        for fps in (30, 60):
            print(f"Entrées tactiles à cadence imposée de {fps} images/s", flush=True)
            subprocess.run(
                [ENGINE, "--headless", "--fixed-fps", str(fps), "--path",
                 Path(temp) / "assets", "--script", ROOT / "tests/touch.gd", "--", "--touch"],
                check=True, timeout=180,
            )


if __name__ == "__main__":
    main()
