#!/usr/bin/env bash
# Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
# License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

set -euo pipefail
cd -- "$(dirname -- "$0")/.."
if ! command -v stylua >/dev/null; then
    echo "Install StyLua to format the Lua sources." >&2
    exit 1
fi

# --check uses the same settings and paths without writing files.
exec stylua --config-path .stylua.toml --verify "$@" main.lua tests videoclip
