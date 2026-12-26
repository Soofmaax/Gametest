"""Rejouer les scripts compilés de nos APK avec le moteur Godot du poste."""
import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'^config/version="([^"]+)"', (ROOT / "project.godot").read_text(), re.M)[1]
APK = ROOT / f"builds/android/Blackout-{VERSION}.apk"
ENGINE = os.environ.get("GODOT", "godot")


def extract(apk, target):
    with zipfile.ZipFile(apk) as package:
        for name in package.namelist():
            if name.startswith("assets/"):
                package.extract(name, target)
    return target / "assets"


def play(assets, fps, test, *args):
    # Seul le pilote provient du dépôt. Les res:// pointent dans l’APK.
    subprocess.run(
        [ENGINE, "--headless", "--fixed-fps", str(fps), "--path", assets,
         "--script", ROOT / "tests" / test, "--", *args],
        check=True, timeout=180,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--previous", type=Path, help="APK précédente pour vérifier la sauvegarde")
    args = parser.parse_args()
    subprocess.run([ROOT / "tools/check_apk.sh", APK], check=True)
    with tempfile.TemporaryDirectory(dir=APK.parent) as temp:
        current = extract(APK, Path(temp) / "current")
        if args.previous:
            subprocess.run(
                [sys.executable, ROOT / "tests/android_upgrade.py", args.previous, APK],
                check=True,
            )
            previous = extract(args.previous, Path(temp) / "previous")
            # Les deux processus partagent un fichier de test, distinct de la partie.
            slot = str(os.getpid())
            play(previous, 60, "reopen.gd", "write", slot)
            play(current, 60, "reopen.gd", "read", slot)
        # Le pilote d’initiation hérite du test tactile et utilise Learner.
        # Monter ces deux pilotes dans la racine temporaire de l’APK extraite.
        pilots = current / "tests"
        pilots.mkdir()
        for filename in ("touch.gd", "learner.gd"):
            shutil.copyfile(ROOT / "tests" / filename, pilots / filename)
        for fps in (30, 60):
            print(f"Entrées tactiles à cadence imposée de {fps} images/s", flush=True)
            play(current, fps, "intro_film.gd", "--touch", "--extract")
            play(current, fps, "touch.gd", "--touch")


if __name__ == "__main__":
    main()
