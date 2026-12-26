#!/usr/bin/env bash
# Contrôle indépendant du paquet livré, sans clé privée ni appareil connecté.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's|^config/version="\(.*\)"$|\1|p' project.godot)
code=$(sed -n 's|^version/code=\([0-9]*\)$|\1|p' export_presets.cfg)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$code" =~ ^[0-9]+$ ]]
apk=${1:-builds/android/Blackout-$version.apk}
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
if [[ -n "$sdk" ]]; then export PATH="$sdk/build-tools/36.1.0:$PATH"; fi
test -s "$apk"
unzip -tq "$apk"
zipalign -c -P 16 4 "$apk"
signature=$(apksigner verify --verbose --print-certs "$apk")
grep -E 'Verified using v[23] scheme|certificate SHA-256' <<< "$signature"
grep -q 'Verified using v2 scheme .*true' <<< "$signature"
badging=$(aapt dump badging "$apk")
manifest=$(aapt dump xmltree "$apk" AndroidManifest.xml)
grep -E '^(package|sdkVersion|targetSdkVersion|native-code):' <<< "$badging"
grep -Fq "package: name='com.soofmaax.blackout' versionCode='$code' versionName='$version'" <<< "$badging"
grep -qx "sdkVersion:'24'" <<< "$badging"
grep -qx "targetSdkVersion:'36'" <<< "$badging"
grep -qx "native-code: 'arm64-v8a' 'armeabi-v7a'" <<< "$badging"
# 0xb = userLandscape, 0x30000 = OpenGL ES 3.0.
grep -Eq 'android:screenOrientation.*0xb$' <<< "$manifest"
grep -Eq 'android:glEsVersion.*0x30000$' <<< "$manifest"
grep -q 'android.intent.category.LAUNCHER' <<< "$manifest"
if grep -Eq 'E: uses-permission|android:debuggable.*0xffffffff' <<< "$manifest"; then
    echo "Permission Android ou débogage inattendu" >&2
    exit 1
fi
files=$(unzip -Z1 "$apk")
for asset in project.binary mission_01.tscn.remap ui/touch.gdc game/guide.gdc game/tutorial.gdc ui/guidance.gdc ui/audio/voice_{intro,countdown,handoff,learn{1..10}}.ogg.import docs/GODOT-LICENSE.txt; do
    grep -Fxq "assets/$asset" <<< "$files"
done
if grep -Eq '(^assets/(tests|builds|ui/source)/|\.(keystore|jks|p12)$)' <<< "$files"; then
    echo "Contenu inattendu dans le paquet" >&2
    exit 1
fi
echo "APK signée, paysage, zéro permission demandée."
sha256sum "$apk"
