#!/bin/bash
# Copyright: Ajatt-Tools and contributors; https://github.com/Ajatt-Tools
# License: GNU GPL, version 3 or later; http://www.gnu.org/licenses/gpl.html

# This script is used to install videoclip in a development mode.
# It just symlinks the videoclip directory to ~/.config/mpv/scripts
# This way, when you change *.lua files, the changes will be applied immediately after restarting mpv.

# Exit immediately if a command exits with a non-zero status
set -euo pipefail

prog=videoclip
mpv_config_dir=~/.config/mpv

die() {
	echo "$*" >&2
	exit 1
}

set_mpv_config_dir() {
	# Determine install directory (path to mpv config directory, e.g. ~/.config/mpv)
	if [[ -n "${MPV_CONFIG_DIR-}" ]]; then
		mpv_config_dir="${MPV_CONFIG_DIR}"
		echo "Installing into (MPV_CONFIG_DIR): $mpv_config_dir"
		return
	fi
	case "$(uname)" in
		Linux)
			if [ -d "$HOME/.var/app/io.mpv.Mpv" ]; then
				# Flatpak
				mpv_config_dir="$HOME/.var/app/io.mpv.Mpv/config/mpv"
				echo "Installing into (flatpak io.mpv.Mpv package): $mpv_config_dir"
			elif [ -d "$HOME/snap/mpv" ]; then
				# Snap mpv
				mpv_config_dir="$HOME/snap/mpv/current/.config/mpv"
				echo "Installing into (snap mpv package): $mpv_config_dir"
			elif [ -d "$HOME/snap/mpv-wayland" ]; then
				# Snap mpv-wayland
				mpv_config_dir="$HOME/snap/mpv-wayland/common/.config/mpv"
				echo "Installing into (snap mpv-wayland package): $mpv_config_dir"
			else
				# ~/.config
				mpv_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/mpv"
				echo "Installing into Config location: $mpv_config_dir"
			fi
			;;
		Darwin)
			mpv_config_dir=~/.config/mpv
			echo "Installing into Config location: $mpv_config_dir"
			;;
		*)
			die "This install script works only on GNU/Linux and macOS."
			;;
	esac
}

delete_existing_installation() {
	if [[ -L $install_dest ]]; then
		rm -f -- "$install_dest"
	elif [[ -e "$install_dest" ]]; then
		gio trash -- "$install_dest" ||
			trash-put -- "$install_dest" ||
			die "Couldn't delete directory: $install_dest"
	fi
}

main() {
	[[ -d $prog ]] || die "Directory does not exist: $prog"
	set_mpv_config_dir
	mkdir -p -- "$mpv_config_dir/scripts" || die "Couldn't create mpv scripts directory."
	install_dest="$mpv_config_dir/scripts/$prog"
	# A clone directly in scripts/ is already active through its root main.lua.
	if [[ $install_dest -ef . || $install_dest -ef "./$prog" ]]; then
		echo "This checkout is already installed at $install_dest"
		return
	fi
	local source_dir dest_dir relative_source
	source_dir=$(cd "./$prog" && pwd -P)
	dest_dir=$(cd "$mpv_config_dir/scripts" && pwd -P)
	# Never trash a directory containing the checkout, even through a parent symlink.
	if [[ ! -L $install_dest && "$source_dir/" == "$dest_dir/$prog/"* ]]; then
		die "Installation destination contains the checkout: $install_dest"
	fi
	# macOS ln does not have GNU ln's --relative option.
	if [[ $(uname) == Darwin ]]; then
		relative_source=$(perl -MFile::Spec -e 'print File::Spec->abs2rel(@ARGV)' "$source_dir" "$dest_dir")
	fi
	echo "Removing existing installation..."
	delete_existing_installation
	echo "Linking directory..."
	if [[ -n ${relative_source:-} ]]; then
		ln -s "$relative_source" "$install_dest"
	else
		ln -sr "./$prog" "$install_dest"
	fi
	echo "${prog} has been installed in development mode."
}

main "$@"
