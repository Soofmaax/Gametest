#!/usr/bin/env bash
# Crée un ZIP privé à remettre aux testeurs, sans publier quoi que ce soit.
set -euo pipefail
cd "$(dirname "$0")/.."
previous=${1:?Indiquer le chemin de la précédente APK de confiance}
version=$(sed -n 's|^config/version="\(.*\)"$|\1|p' project.godot)
name="Blackout-$version"
apk="builds/android/$name.apk"
notice=docs/BETA-ANDROID.txt
tools/check_apk.sh "$apk"
python3 tests/android_upgrade.py "$previous" "$apk"
hash=$(sha256sum "$apk" | cut -d' ' -f1)
if ! grep -Fxq "$hash" "$notice" || ! grep -Fq "$name.apk" "$notice"; then
    echo "Vérifier la version et l’empreinte dans $notice avant diffusion." >&2
    exit 1
fi
cd builds/android
sha256sum "$name.apk" > "$name.apk.sha256"
# Liste fermée. -FS supprime aussi toute entrée qui ne figure plus dans la liste.
zip -q -FS -j "$name-testeurs.zip" "$name.apk" "$name.apk.sha256" "../../$notice"
unzip -tq "$name-testeurs.zip"
test "$(unzip -p "$name-testeurs.zip" "$name.apk" | sha256sum | cut -d' ' -f1)" = "$hash"
sha256sum "$name-testeurs.zip"
