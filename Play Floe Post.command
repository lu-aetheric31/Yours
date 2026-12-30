#!/bin/zsh
cd "${0:A:h}" || exit 1
for engine in "../Engine/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot" "${commands[godot]:-}"; do
    if [[ -x "$engine" ]]; then
        if [[ ! -d .godot/imported ]]; then
            "$engine" --headless --import --path "$PWD" || exit 1
        fi
        exec "$engine" --path "$PWD"
    fi
done
echo "Open project.godot with Godot 4.8 to play."
exit 1
