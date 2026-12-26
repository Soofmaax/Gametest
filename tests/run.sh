#!/usr/bin/env bash
# Lancer depuis n’importe quel répertoire. Les tests utilisent des sauvegardes séparées.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
"$engine" --headless --import
for test in tests/movement ai/tests tests/checkpoints tests/routes tests/input_routes ui/source/test ui/source/test_audio ui/source/test_touch tests/dossier view/check tests/smoke; do
    echo "== $test =="
    flags=()
    if [[ "$test" == tests/input_routes ]]; then flags=(--fixed-fps 60); fi
    timeout 120 "$engine" --headless "${flags[@]}" --script "res://$test.gd"
done
for stage in write read; do
    # Le moteur peut signaler une fuite à la sortie malgré un code de retour nul.
    output=$(timeout 60 "$engine" --headless --fixed-fps 60 --script res://tests/reopen.gd -- "$stage" "$$" 2>&1) || {
        printf '%s\n' "$output" >&2
        exit 1
    }
    printf '%s\n' "$output"
    if grep -Eq 'ERROR:|instances were leaked' <<< "$output"; then exit 1; fi
done
echo "== tests/touch =="
timeout 150 "$engine" --headless --fixed-fps 60 --script res://tests/touch.gd -- --touch
