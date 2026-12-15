#!/usr/bin/env bash

set -euo pipefail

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
if is_installed flatpak; then
	echo "flatpak is already installed, skipping installation."
else
	echo "flatpak could not be found, installing..."
	sudo apt-get install --yes flatpak
	flatpak remote-add --user --if-not-exists flathub \
		https://flathub.org/repo/flathub.flatpakrepo
fi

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

	sudo dra download "https://github.com/kem-a/AppManager" \
		--select "AppManager-{tag}-anylinux-x86_64.AppImage" \
		--output "$HOME/AppManager.AppImage" \
		--install

	link_command_in_usr_local_bin "$HOME/.local/bin/app-manager" app-manager
	link_command_in_usr_local_bin "$HOME/.local/bin/app-manager" am
fi

# deb-get (selected packages in Debian format)
if is_installed deb-get; then
	echo "deb-get is already installed, skipping installation."
else
	echo "deb-get is not installed, installing..."
	sudo dra download "https://github.com/wimpysworld/deb-get" \
			--select "deb-get_{tag}_all.deb" \
			--output "$HOME/deb-get.deb" \
			--install
	deb-get update
fi

# Topgrade (detects and updates all package managers)
deb-get install topgrade
mkdir -p "$HOME/.config"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cp "$script_dir/topgrade.toml" "$HOME/.config/topgrade.toml"
link_command_in_usr_local_bin /usr/bin/topgrade update

update # Run all configured updates and clean up afterward.
