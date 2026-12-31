#!/bin/bash

##################################################################################################
# Authors:                                                                                       #
#   Anantha Raju C <arcswdev@gmail.com>                                                          #
#   Various Open Source Projects                                                                 #
#                                                                                                #
# Description:                                                                                   #
#  A post-installation bash script for Ubuntu                                                    #
#                                                                                                #
# Legal Preamble:                                                                                #
#                                                                                                #
# This script is released under the MIT License. See the LICENSE file in this repository.        #
##################################################################################################

# Under sudo, HOME is /root, so look up the person who actually ran the script.
TARGET_USER=${SUDO_USER:-$(id -un)}
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)

# Log Location on system.
LOG_LOCATION=$TARGET_HOME/Downloads
# Create the folder and log as that user, so they are not left owned by root.
sudo -u "$TARGET_USER" mkdir -p "$LOG_LOCATION"
sudo -u "$TARGET_USER" touch "$LOG_LOCATION/post-install-script.log"
exec > >(tee -i "$LOG_LOCATION/post-install-script.log")
exec 2>&1

c='\e[32m' # Coloured echo (Green)
y=$'\033[38;5;11m' # Coloured echo (yellow)
r='tput sgr0' #Reset colour after echo

# Note what fails, so the script can say so at the end.
FAILED=()
install() { sudo apt-get install -y "$@" || FAILED+=("$*"); }
install_snap() { sudo snap install "$1" || FAILED+=("$1 (snap)"); }

#Display Banner
if [[ ! -z $(which figlet) ]]; then
    figlet AutoSetup
    echo -e "${y} - By Anantha Raju C"
else 
echo -e "\n\n\n\n
 _     _ _                              ______                   _____                      _ _ 
| |   | | |                _           (_____ \          _      (_____)           _        | | |
| |   | | | _  _   _ ____ | |_ _   _    _____) )__   ___| |_       _   ____   ___| |_  ____| | |
| |   | | || \| | | |  _ \|  _) | | |  |  ____/ _ \ /___)  _)     | | |  _ \ /___)  _)/ _  | | |
| |___| | |_) ) |_| | | | | |_| |_| |  | |   | |_| |___ | |__    _| |_| | | |___ | |_( ( | | | |
 \______|____/ \____|_| |_|\___)____|  |_|    \___/(___/ \___)  (_____)_| |_(___/ \___)_||_|_|_|                                                                                                                                                                                        
						                                       - By Anantha Raju C\n\n\n"
fi

# 5 seconds wait time to start the setup
for i in `seq 5 -1 1` ; do echo -ne "$i\rThe setup will start in..." ; sleep 1 ; done

echo -e "${c}Log Location should be: [ $LOG_LOCATION ]"

cd "$TARGET_HOME"

echo -e "${c}\nRefreshing package lists."; $r
sudo apt-get update

echo -e "${c}\nRemoving unwanted packages."; $r
sudo apt autoremove -y


echo -e "${c}htop - An interactive process viewer."; $r
install_snap htop


echo -e "${c}bpytop - Linux/OSX/FreeBSD resource monitor."; $r
install_snap bpytop


echo -e "${c}cpufetch - Simple yet fancy CPU architecture fetching tool."; $r
install_snap cpufetch


echo -e "${c}fastfetch or neofetch - A command-line system information tool."; $r
if apt-cache show fastfetch >/dev/null 2>&1; then install fastfetch; else install neofetch; fi


echo -e "${c}bat - A cat(1) clone with syntax highlighting and Git integration."; $r
install bat

echo -e "${c}Adding batcat alias."; $r
if ! grep -qs "alias cat='batcat'" "$TARGET_HOME/.bashrc"; then echo "alias cat='batcat'" >> "$TARGET_HOME/.bashrc"; fi


echo -e "${c}speedtest-cli - Command line interface for testing internet bandwidth using speedtest.net"; $r
install speedtest-cli


echo -e "${c}terminator - multiple GNOME terminals in one window."; $r
install terminator

echo -e "${c}tmux - terminal multiplexer"; $r
install tmux


echo -e "${c}gdu - Fast disk usage analyzer with console interface written in Go."; $r
install gdu


echo -e "${c}wget - GNU Wget is a free software package for retrieving files using HTTP, HTTPS, FTP and FTPS, the most widely used Internet protocols."; $r
install wget


# Developer tools

echo -e "${c}git - Distributed version control."; $r
install git

echo -e "${c}gh - GitHub from the command line."; $r
install gh

echo -e "${c}curl - Transfer data with URLs."; $r
install curl

echo -e "${c}build-essential - Compiler, make and friends, needed to build many packages."; $r
install build-essential

echo -e "${c}python3-venv and pip - Virtual environments and packages for Python."; $r
install python3-venv
install python3-pip

echo -e "${c}zsh - The Z shell. Your default shell is not changed."; $r
install zsh

echo -e "${c}docker and compose - Containers, from Ubuntu's own packages."; $r
# Installing docker.io over Docker's own packages would let apt remove them.
if command -v docker >/dev/null && ! dpkg -s docker.io >/dev/null 2>&1; then
    echo "Skipped: Docker is already installed."
else
    install docker.io
    install docker-compose-v2
fi


echo -e "${c}google chrome - Cross-platform web browser developed by Google."; $r
if [[ $(dpkg --print-architecture) == amd64 ]]; then
    tmp=$(mktemp -d) && chmod 755 "$tmp"
    if wget -O "$tmp/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb; then
        install "$tmp/chrome.deb"
    else
        FAILED+=("google chrome (download)")
    fi
    rm -rf "$tmp"
else
    echo "Skipped: Google publishes this package for amd64 only."
fi

# Various utilities

echo -e "${c}vlc - media player."; $r
install vlc

# Final Upgrade and Update Command

echo -e "${c}Updating and upgrading to finish post-install script."; $r
sudo apt-get update
sudo apt-get upgrade -y
echo -e "${c}Fixing broken installation."; $r
sudo apt-get --fix-broken install -y

# Installation complete.

if (( ${#FAILED[@]} )); then
    echo -e "${y}Finished, but these did not install:"
    printf '  %s\n' "${FAILED[@]}"
    echo "See $LOG_LOCATION/post-install-script.log"
    exit 1
fi
echo -e "${c}All done! Please reboot the computer."

# END OF SCRIPT
