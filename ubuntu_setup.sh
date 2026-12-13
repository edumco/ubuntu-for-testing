#!/bin/bash

# Updates all apps

	sudo apt-get update && sudo apt-get upgrade --yes
	sudo apt-get autoremove --purge --yes # removes unused dependencies
	sudo apt-get autoclean --yes # removes downloaded files
	sudo snap set system refresh.retain=2 # reduce unused dependencies
	sudo snap refresh
	 
# Essential Packages
	
	sudo apt-get install --yes "$(check-language-support)" # Language Support
	sudo apt-get install --yes ubuntu-drivers-common # Third-party drivers
	sudo apt-get install --yes ubuntu-restricted-extras # Media codecs and fonts
	sudo apt-get install --yes curl wget # download tools used in scripts 
	sudo apt-get install --yes git git-doc # git

# Flatpak support

	sudo apt-get install --yes flatpak
	flatpak remote-add --user --if-not-exists \
	flathub https://flathub.org/repo/flathub.flatpakrepo

# DRA (Download Release Assets from GitHub) Helps installation directly from GitHub 

	curl --silent --show-error --fail --proto '=https'\
		--location https://raw.githubusercontent.com/devmatteini/dra/refs/heads/main/install.sh \
		--output install.sh 

	bash install.sh --to "$HOME/.local/bin/dra"

	sudo ln -s "$HOME/.local/bin/dra" /usr/local/bin/dra

	source "$HOME.profile"

# AppImage apps support

	# Removes conflicting AppImageLauncher if installed	
	sudo apt remove --purge appimagelauncher
	rm "$HOME/Applications/appimagelauncher*"
	rm "$HOME/Applications/AppImage*"
	rm "$HOME/.config/appimagelauncher.cfg"

	# Installs support for old AppImage apps 
	sudo apt-get --yes install libfuse2t64
	
	# Install AppManager (install and uninstall AppImages)
	readonly am_repo="https://github.com/kem-a/AppManager"
	readonly am_fileSelector="AppManager-{tag}-anylinux-x86_64.AppImage"
	readonly am_downloadOutput="$HOME/AppManager.AppImage"
	
	sudo dra download "${am_repo}"\
		--select "${am_fileSelector}" \
		--output "${am_downloadOutput}" \
		--install


# Deb-get (selected packages in debian format)

	readonly debget_repo="https://github.com/wimpysworld/deb-get"
	readonly debget_fileSelector="deb-get_{tag}-1_all.deb"
	readonly debget_downloadOutput="$HOME/deb-get.deb"

	sudo dra download "${debget_repo}" \
		--select "${debget_fileSelector}" \
		--output "${debget_downloadOutput}" \
		--install

	deb-get update # populates the deb-get database with all available packages

# Topgrade (Detects and updates all package managers of your machine

	deb-get install topgrade

	# Make sure config exists
	touch "$HOME/.config/topgrade.toml"

	# Adds my default config to topgrade.toml
	cat topgrade.toml > "$HOME/.config/topgrade.toml"

# Alias 'update' (An easy command to use everyday)
	
	# Make sure .bash_aliases exists
	touch "$HOME/.bash_aliases"
	
	# Adds 'update' alias
	echo "alias update=topgrade"
	
	# Reloads the bash session
	source "$HOME/.profile"
	source "$HOME/.bashrc"
	
	# Test the alias
	update
