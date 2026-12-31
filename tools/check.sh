#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
tmp="$(mktemp -d)"
trap 'rmdir "$tmp"' EXIT
"$GODOT" --headless --import
"$GODOT" --headless --script tests/solve.gd
"$GODOT" --headless --script tests/airmail.gd
"$GODOT" --headless --script tests/stamps.gd
"$GODOT" --headless --script tests/swing.gd
"$GODOT" --headless --script tests/pocket.gd
FLOE_TEST_PATH="$tmp/profile.cfg" "$GODOT" --headless --script tests/profile.gd
"$GODOT" --headless --script tests/play.gd -- --test
