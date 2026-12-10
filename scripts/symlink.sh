#!/usr/bin/env bash
# Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
# License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

set -euo pipefail

find_mpv_config_dir() {
    if [[ -n ${MPV_CONFIG_DIR:-} ]]; then
        echo "$MPV_CONFIG_DIR"
        return
    fi
    case "$(uname -s)" in
        Linux)
            if [[ -d "$HOME/.var/app/io.mpv.Mpv" ]]; then
                echo "$HOME/.var/app/io.mpv.Mpv/config/mpv"
            elif [[ -d "$HOME/snap/mpv" ]]; then
                echo "$HOME/snap/mpv/current/.config/mpv"
            elif [[ -d "$HOME/snap/mpv-wayland" ]]; then
                echo "$HOME/snap/mpv-wayland/common/.config/mpv"
            else
                echo "${XDG_CONFIG_HOME:-$HOME/.config}/mpv"
            fi
            ;;
        Darwin) echo "$HOME/.config/mpv" ;;
        *) echo "Set MPV_CONFIG_DIR to your mpv configuration directory." >&2; return 1 ;;
    esac
}

root=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
config_dir=$(find_mpv_config_dir)
dest="$config_dir/scripts/videoclip"
if [[ "$dest" -ef "$root" || "$dest" -ef "$root/videoclip" ]]; then
    echo "This checkout is already installed at $dest"
    exit 0
fi
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "Move the existing installation at $dest before linking this checkout." >&2
    exit 1
fi
mkdir -p -- "$config_dir/scripts"
ln -s -- "$root/videoclip" "$dest"
echo "Linked $dest to $root/videoclip"
