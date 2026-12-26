"""Contrôler deux APK successives sans appareil ni clé de signature."""
import argparse
import os
from pathlib import Path
import re
import subprocess


def inspect(apk):
    apk = apk.resolve(strict=True)
    badging = subprocess.check_output(["aapt", "dump", "badging", apk], text=True)
    package = re.search(
        r"^package: name='([^']+)' versionCode='([0-9]+)' versionName='([^']*)'",
        badging, re.MULTILINE,
    )
    if not package:
        raise ValueError(f"Métadonnées de version manquantes dans {apk}")
    name, code, version = package.groups()
    signature = subprocess.check_output(
        ["apksigner", "verify", "--print-certs", apk], text=True,
    )
    # Comparer tous les signataires, sans dépendre de leur ordre d'affichage.
    fingerprints = re.findall(
        r"^Signer #[0-9]+ certificate SHA-256 digest: ([0-9a-f]{64})$",
        signature, re.MULTILINE | re.IGNORECASE,
    )
    if not fingerprints:
        raise ValueError(f"Empreinte de certificat manquante dans {apk}")
    print(f"{apk.name} · {name} · {version} (versionCode {code})", flush=True)
    return name, int(code), sorted(digest.lower() for digest in fingerprints)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ancienne", type=Path)
    parser.add_argument("nouvelle", type=Path)
    args = parser.parse_args()
    sdk = os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT")
    if sdk:
        build_tools = Path(sdk) / "build-tools/36.1.0"
        os.environ["PATH"] = str(build_tools) + os.pathsep + os.getenv("PATH", os.defpath)
    old_name, old_code, old_certs = inspect(args.ancienne)
    name, code, certs = inspect(args.nouvelle)
    if name != old_name:
        raise ValueError("Identifiants de paquet différents")
    if certs != old_certs:
        raise ValueError("Empreintes SHA-256 des certificats différentes")
    if code <= old_code:
        raise ValueError(f"versionCode doit augmenter ({old_code} → {code})")
    print("Identifiant et certificats inchangés, versionCode supérieur.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Échec du contrôle de mise à jour · {error}")
