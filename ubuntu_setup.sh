#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

link_command_in_usr_local_bin() {
	sudo ln -sfn "$1" "/usr/local/bin/$2"
}

is_installed() {
	local command_name="$1"

	command -v "$command_name" &>/dev/null ||
		[ -x "$HOME/.local/bin/$command_name" ] ||
		[ -x "/usr/local/bin/$command_name" ]
}

# Update system and install essential packages
sudo apt-get update
sudo apt-get upgrade --yes
sudo snap refresh
sudo apt-get install --yes \
	"$(check-language-support)" \
	ubuntu-drivers-common \
	ubuntu-restricted-extras \
	curl wget git git-doc

# Flatpak support
sudo apt-get install --yes flatpak
flatpak remote-add --user --if-not-exists flathub \
	https://flathub.org/repo/flathub.flatpakrepo

# DRA (Download Release Assets from GitHub)
if is_installed dra; then
	echo "dra is already installed, skipping installation."
else
	echo "dra could not be found, installing..."
	curl --silent --show-error --fail --proto '=https' \
		--location https://raw.githubusercontent.com/devmatteini/dra/refs/heads/main/install.sh |
		bash -s -- --to "$HOME/.local/bin/dra"
	link_command_in_usr_local_bin "$HOME/.local/bin/dra" dra
fi

# AppImage support via AppManager (AppImageLauncher is not compatible with AppManager)
if is_installed appimagelauncher; then
	echo "AppImageLauncher is installed, removing..."
	sudo apt-get remove --purge --yes appimagelauncher
	rm -f \
		"$HOME"/Applications/appimagelauncher* \
		"$HOME"/Applications/AppImage* \
		"$HOME/.config/appimagelauncher.cfg"
fi

if is_installed app-manager; then
	echo "AppManager is already installed, skipping installation."
else
	echo "AppManager could not be found, installing..."
	sudo apt-get install --yes libfuse2t64

	readonly am_repo="https://github.com/kem-a/AppManager"
	readonly am_file_selector="AppManager-{tag}-anylinux-x86_64.AppImage"
	readonly am_download_output="$HOME/AppManager.AppImage"

	sudo dra download "$am_repo" \
		--select "$am_file_selector" \
		--output "$am_download_output" \
		--install
	link_command_in_usr_local_bin "$HOME/.local/bin/app-manager" app-manager
	link_command_in_usr_local_bin "$HOME/.local/bin/app-manager" am
fi

# deb-get (selected packages in Debian format)
if is_installed deb-get; then
	echo "deb-get is already installed, skipping installation."
else
	readonly debget_repo="https://github.com/wimpysworld/deb-get"
	readonly debget_file_selector="deb-get_{tag}_all.deb"
	readonly debget_download_output="$HOME/deb-get.deb"

	sudo dra download "$debget_repo" \
		--select "$debget_file_selector" \
		--output "$debget_download_output" \
		--install

	deb-get update
	
fi

# Topgrade (detects and updates all package managers)
deb-get install topgrade
mkdir -p "$HOME/.config"
cp "$script_dir/topgrade.toml" "$HOME/.config/topgrade.toml"
link_command_in_usr_local_bin /usr/bin/topgrade update

update # Run all configured updates and clean up afterward.
