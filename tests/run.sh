#!/usr/bin/env bash
# Lancer depuis n’importe quel répertoire. Les tests utilisent des sauvegardes séparées.
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
"$engine" --headless --import
for test in tests/movement ai/tests tests/checkpoints tests/routes tests/input_routes ui/source/test ui/source/test_audio tests/dossier view/check tests/smoke; do
    echo "== $test =="
    flags=()
    if [[ "$test" == tests/input_routes ]]; then flags=(--fixed-fps 60); fi
    timeout 120 "$engine" --headless "${flags[@]}" --script "res://$test.gd"
done
for stage in write read; do
    timeout 60 "$engine" --headless --script res://tests/reopen.gd -- "$stage" "$$"
done
