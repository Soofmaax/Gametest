#!/usr/bin/env bash
# JDK 17, SDK Android et modèles Godot 4.8. Voir docs/ANDROID.md.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Définir la clé de test hors du dépôt}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?Définir son alias}"
: "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Définir le mot de passe de la clé}"
key=$(realpath "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH")
if [[ ! -r "$key" || "$key" == "$PWD/"* ]]; then
    echo "Le fichier de signature doit être lisible et hors du projet." >&2
    exit 1
fi
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$key"
engine=${GODOT:-godot}
mkdir -p builds/android
touch builds/.gdignore
"$engine" --headless --import
"$engine" --headless --export-release Android
tools/check_apk.sh
version=$(sed -n 's|^config/version="\(.*\)"$|\1|p' project.godot)
(cd builds/android && sha256sum "Blackout-$version.apk" > "Blackout-$version.apk.sha256")
