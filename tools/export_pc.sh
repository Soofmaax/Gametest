#!/usr/bin/env bash
# Dépendances locales : Bash, Godot 4.8 + modèles, zip, unzip, sha256sum.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
mkdir -p builds/{windows,linux}/licences
touch builds/.gdignore
"$engine" --headless --import
"$engine" --headless --export-release "Windows Desktop"
"$engine" --headless --export-release Linux

package() {
    local platform=$1 binary=$2 name=$3
    cp docs/JOUER.txt "builds/$platform/"
    cp docs/GODOT-*.txt docs/nycstreets-LICENSE.md ui/Anton-OFL.txt ui/DejaVu-LICENSE.txt "builds/$platform/licences/"
    (
        cd "builds/$platform"
        test -s "$binary"
        zip -q -FS "../$name.zip" "$binary" JOUER.txt licences/{GODOT-LICENSE.txt,GODOT-COPYRIGHT.txt,nycstreets-LICENSE.md,Anton-OFL.txt,DejaVu-LICENSE.txt}
        unzip -tq "../$name.zip"
    )
}
package windows Blackout.exe Blackout-Windows-x64
package linux Blackout.x86_64 Blackout-Linux-x64
cd builds
sha256sum Blackout-{Windows,Linux}-x64.zip > SHA256SUMS.txt
sha256sum --check SHA256SUMS.txt
