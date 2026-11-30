#!/bin/bash

# This script is used to install the user's necesary software for macOS.

set -e
set -o pipefail

# Get 'server' and 'developer' from positional arguments, or default to null
server="${1:-}"
developer="${2:-}"

if [[ -z "$server" || -z "$developer" ]]; then
    echo "Error: Both 'server' and 'developer' arguments must be provided."
    echo "Usage: $0 <server> <developer>"
    exit 1
fi

###############################################################################
# Install Essential Software
###############################################################################

echo "Installing essential software..."

# Download Xcode CLI tools
if ! xcode-select -p &> /dev/null; then
    xcode-select --install
fi

# Server setup does not require Homebrew. Install VirtualBox directly, then
# create the Home Assistant VM.
if [[ "${server}" =~ ^[Yy]$ ]]; then
    bash server/install-virtualbox.sh
    bash server/install-hass.sh
    exit 0
fi

# Download Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Update and upgrade Homebrew
brew update
brew upgrade

# Install essential packages
brew install git gnupg btop nmap cmatrix fastfetch neovim php

# Audiobook packages
brew tap sandreas/tap
brew install ffmpeg fdk-aac-encoder mp4v2
brew install --ignore-dependencies sandreas/tap/m4b-tool

# Install Python
brew install pyenv pyenv-virtualenv
pyenv install --skip-existing 3.11.9
pyenv global 3.11.9

# Install developer packages
if [[ -z "${developer}" || "${developer}" =~ ^[Yy]$ ]]; then

    # Create Developer directories
    mkdir -p ~/Developer/Repositories
    mkdir -p ~/Developer/Virtual\ Machines/Disk\ Images
    mkdir -p ~/Developer/Scripts

    # Install Google Cloud SDK
    brew install google-cloud-sdk
    
    # Download and install nvm
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash

    # in lieu of restarting the shell
    \. "$HOME/.nvm/nvm.sh"

    # Download and install Node.js
    nvm install 22

    # Verify the Node.js version
    node -v
    nvm current
    npm -v
    
    # Install yarn
    npm install --global yarn
fi

###############################################################################
# Get Dotfiles
###############################################################################

read -p "Do you want to get dotfiles? (Y/n): " dotfiles
if [[ -z "${dotfiles}" || "${dotfiles}" =~ ^[Yy]$ ]]; then
    sh utils/get-dotfiles.sh
fi

###############################################################################
# Generate SSH key for Github                                   
###############################################################################

read -p "Do you want to generate an SSH key for Github? (Y/n): " ssh_key
if [[ -z "${ssh_key}" || "${ssh_key}" =~ ^[Yy]$ ]]; then
    ssh-keygen -t ecdsa -b 521 -C "aguilarcarboni@gmail.com"
    cat ~/.ssh/id_ecdsa.pub
    read -sp "Please make sure you have copied this SSH key and will add it to Github." key_confirmation
    eval "$(ssh-agent -s)"
    ssh-add --apple-use-keychain ~/.ssh/id_ecdsa
fi

###############################################################################
# Install Essential Applications
###############################################################################

# Install mas
brew install mas

# WhatsApp
mas install 310633997

# Wipr
mas install 1662217862

# Amphetamine
mas get 937984704

# ChatGPT
brew install --cask chatgpt

# Obsidian
brew install --cask obsidian

# Cap
brew install --cask cap

# Markdown previews in Quick Look (regular and developer machines only)
if [[ "${server}" =~ ^[Nn]$ ]]; then
    brew install --cask --force qlmarkdown
    attributes=$(xattr /Applications/QLMarkdown.app)
    if [[ "$attributes" == *com.apple.quarantine* ]]; then
        xattr -d com.apple.quarantine /Applications/QLMarkdown.app
    fi
    qlmanage -r
    if pgrep -x Finder > /dev/null; then
        killall Finder
    fi
fi

# Multiviewer

# Smart Comic Reader (manual App Store installation)

# Swiptv (manual App Store installation)

###############################################################################
# Install Optional Applications
###############################################################################

# Office tools
read -p "Do you want to install Office tools? (Y/n): " office_tools
if [[ -z "${office_tools}" || "${office_tools}" =~ ^[Yy]$ ]]; then

    # Pages
    mas install 361309726
    
    # Numbers
    mas install 361304891
    
    # Keynote
    mas install 361285480
    
fi

###############################################################################
# Install Essential Developer Tools                                                     
###############################################################################

if [[ -z "${developer}" || "${developer}" =~ ^[Yy]$ ]]; then
    
    # Xcode
    mas install 497799835

    # Select Xcode Version
    sudo xcode-select -s /Applications/Xcode.app/Contents/Developer

    # VS Code
    brew install --cask visual-studio-code

    # Beyond Compare
    brew install --cask beyond-compare

    # Google Cloud CLI
    brew install --cask gcloud-cli
    
fi

###############################################################################
# Install Optional Developer Tools
###############################################################################

if [[ -z "${developer}" || "${developer}" =~ ^[Yy]$ ]]; then

    # Docker
    read -p "Install Docker? (Y/n): " docker
    if [[ -z "${docker}" || "${docker}" =~ ^[Yy]$ ]]; then
        brew install --cask docker
    fi

    # SF Symbols
    read -p "Install SF Symbols? (Y/n): " sf_symbols
    if [[ -z "${sf_symbols}" || "${sf_symbols}" =~ ^[Yy]$ ]]; then
        brew install --cask sf-symbols
    fi

fi

echo "Successfully installed software."
exit 0
