#!/bin/bash

# shellcheck disable=SC1009,SC1083,SC1091,SC2046,SC2250

# Updates all apps

	sudo apt-get update && sudo apt-get upgrade --yes
	sudo apt-get autoremove --purge --yes # removes unused dependencies
	sudo apt-get autoclean --yes # removes downloaded files
	sudo snap set system refresh.retain=2 # reduce unused dependencies
	sudo snap refresh
	 
# Essential Packages
	
	sudo apt-get install --yes $(check-language-support) # Language Support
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

	source "$HOME/.profile"

# AppImage apps support

	# Installs support for old AppImage apps 
	sudo apt-get --yes install libfuse2t64
	
	# Install AppManager (install and uninstall AppImages)
	sudo dra download https://github.com/kem-a/AppManager \
		--select AppManager-{tag}-anylinux-x86_64.AppImage \
		--output "$HOME/app-manager" \
		--install

	source "$HOME/.profile" 

	# Removes conflicting AppImageLauncher if installed	
	sudo apt remove --purge appimagelauncher
	$HOME/Applications/AppManager uninstall $HOME/Applications/AppImageLauncher
	rm $HOME/Applications/appimagelauncher*
	rm $HOME/Applications/AppImage*

# Deb-get (selected packages in debian format)

	sudo dra download https://github.com/wimpysworld/deb-get \
		--select deb-get_{tag}-1_all.deb \
		--output "$HOME/deb-get.deb" \
		--install

	deb-get update # populates the deb-get database with all available packages

# Topgrade (Detects and updates all package managers of your machine

	deb-get install topgrade

	# Make sure config exists
	touch "$HOME/.config/topgrade.toml"

	# rewrites config
	{
		[linux]
		sudo_command = "sudo"
		sudo_loop = true
		ask_retry = false
		
		[commands]
		"Clean up old snaps" = "snap list --all | awk '/disabled/{print $1" --revision "$3}' | xargs -rn3 sudo snap remove"
		
		[containers]
		system_prune = true
		
		[git]
		# Whether to perform a `git fetch` instead of `git pull`
		fetch_only = true
		
		# When a repo is not on its default branch, fetch the default branch
		fallback_to_fetch_default = false
		
		[skills]
		# Package runner to use to run the `skills` CLI when no local `skills`
		package_manager = "pnpm"
	
	} > "$HOME/.config/topgrade.toml"

# Alias 'update' (An easy command to use everyday)
	
	# Make sure .bash_aliases exists
	touch "$HOME/.bash_aliases"
	
	# Adds 'update' alias
	echo "alias update=topgrade --yes --cleanup"
	
	# Reloads the bash session
	source "$HOME/.profile"
	source "$HOME/.bashrc"
	
	# Test the alias
	update
