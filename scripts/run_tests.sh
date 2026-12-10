#!/usr/bin/env bash
# Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
# License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

set -euo pipefail

run_mpv_tests() {
    local script_path=$1
    # The encoder suites select both audio tracks and also disable audio.
    local graph='testsrc=duration=2:size=320x240:rate=1[out0];anullsrc=d=2[out1];anullsrc=d=2[out2]'
    VIDEOCLIP_TEST=TRUE mpv \
        --no-config --config-dir="$MPV_CONFIG_DIR" --load-scripts=no --no-msg-color --msg-level=statusline=no \
        --script="$script_path" --vo=null --ao=null --frames=1 \
        "av://lavfi:$graph"
}

check_mpv_test_output() {
    # A Lua startup error can leave mpv playing until EOF with exit status 0.
    awk '
        { print }
        $0 == "[videoclip] RUNNING TESTS" { started = 1 }
        !started && $0 == "[videoclip] Read config file: videoclip.conf" {
            print "Test startup read playback settings before running the suites." > "/dev/stderr"
            exit 1
        }
        $0 == "[videoclip] TESTS PASSED" { passed = 1 }
        END {
            if (!passed) {
                print "mpv exited without reporting suite success." > "/dev/stderr"
                exit 1
            }
        }
    '
}

main() {
    # Exercise the installed script layout without using personal settings.
    MPV_CONFIG_DIR=$(mktemp -d "${TMPDIR:-/tmp}/videoclip-tests.XXXXXXXX")
    export MPV_CONFIG_DIR
    trap 'rm -rf -- "$MPV_CONFIG_DIR"' EXIT
    mkdir -p "$MPV_CONFIG_DIR/scripts" "$MPV_CONFIG_DIR/script-opts"
    local script_path="$MPV_CONFIG_DIR/scripts/videoclip"
    ln -s "$PWD/videoclip" "$script_path"
    lua tests/run.lua
    luajit tests/run.lua
    # Pass the temporary symlink so mpv tests this checkout.
    run_mpv_tests "$script_path" 2>&1 | check_mpv_test_output
}

main "$@"
