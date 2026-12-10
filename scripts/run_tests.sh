#!/usr/bin/env bash
# Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
# License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html
# Code adapted from mpvacious.

set -euo pipefail
cd -- "$(dirname -- "$0")/.."

lua tests/run.lua
luajit tests/run.lua

# Test the installed directory layout without reading the user's scripts or settings.
MPV_CONFIG_DIR=$(mktemp -d "${TMPDIR:-/tmp}/videoclip-tests.XXXXXXXX")
export MPV_CONFIG_DIR
trap 'rm -rf -- "$MPV_CONFIG_DIR"' EXIT
mkdir -p "$MPV_CONFIG_DIR/scripts" "$MPV_CONFIG_DIR/script-opts"
ln -s "$PWD/videoclip" "$MPV_CONFIG_DIR/scripts/videoclip"

# The encoder suites switch between audio tracks 1 and 2 and also disable audio.
source_graph='testsrc=duration=2:size=320x240:rate=1[out0];anullsrc=d=2[out1];anullsrc=d=2[out2]'

# A Lua error can let mpv reach EOF with a zero exit status. Require suite success too.
VIDEOCLIP_TEST=TRUE mpv \
    --no-config --config-dir="$MPV_CONFIG_DIR" --load-scripts=no \
    --script="$MPV_CONFIG_DIR/scripts/videoclip" \
    --msg-level=all=no,videoclip=warn --no-msg-color --msg-level=statusline=no \
    --vo=null --ao=null --frames=1 \
    "av://lavfi:$source_graph" 2>&1 | awk '
        { print }
        $0 == "[videoclip] TESTS PASSED" { passed = 1 }
        END {
            if (!passed) {
                print "mpv exited without reporting suite success." > "/dev/stderr"
                exit 1
            }
        }
    '
