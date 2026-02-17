#!/bin/sh
# set -eux
set -u

SYSOS=$(uname -s)
UNAME_MACHINE=$(uname -m)
if [ "${UNAME_MACHINE}" = "arm64" ]; then
  # On ARM macOS
  export HOMEBREW_PREFIX="/opt/homebrew"
else
  # On Intel macOS,
  export HOMEBREW_PREFIX="/usr/local"
fi

. ./pm_extended.sh

checkSystemInfo() {
  printf "Checking system info before installation...\n"

  mem_total_bytes=$(sysctl -n hw.memsize)
  mem_total_mb=$((mem_total_bytes / 1024 / 1024))
  if [ $mem_total_mb -lt 2048 ]; then
    printf "memory size must largger than 2GB, recommend 4G.\n"
    false
  fi

  # TODO: check free storage 32G minimum
}

InstallPrerequisites() {
  checkSystemInfo || return

  if [ "${SYSOS}" = "Darwin" ]; then

    if [ ! -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
      print "
        # macOS Requirements for Homebrew
        # An Apple Silicon CPU or 64-bit Intel CPU 1
        # macOS Sonoma (14) (or higher) installed on officially supported hardware2
        # Command Line Tools (CLT) for Xcode (from xcode-select --install or https://developer.apple.com/download/all/) or Xcode 3
        # The Bourne-again shell for installation (i.e. bash) 4
      "

      # Option to install XCode Command Line Tools:
      # If you haven't already installed Xcode Command Line Tools,
      # you'll see a message that "The Xcode Command Line Tools will be installed."
      xcode-select --install

      #  install homebrew silently, bash works, not sh
      NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

      eval "${HOMEBREW_PREFIX}/bin/brew shellenv"
      # check that Homebrew is installed properly.
      brew doctor
      brew analytics off # disable Homebrew’s analytics
      brew update
    else
      eval "${HOMEBREW_PREFIX}/bin/brew shellenv"
      # HOMEBREW_REPOSITORY="${HOMEBREW_PREFIX}/Homebrew"
    fi

  fi
}

UninstallPrerequisites() {
  if [ -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"
  fi

  [ -f "${HOME}/.profile" ] && rm -f "${HOME}/.profile"
  [ -d "${HOME}/.rustup" ] && rm -rf "${HOME}/.rustup"
  [ -d "${HOME}/tmp" ] && rm -rf "${HOME}/tmp"
  [ -d "${HOME}/.cache" ] && rm -rf "${HOME}/.cache"
  [ -d "${HOME}/.local/share" ] && rm -rf "${HOME}/.share"
  [ -d "${HOME}/.local/state" ] && rm -rf "${HOME}/.state"
}

InstallPackages() {
  printf "Install packages with brew on macos.\n"
  export HOMEBREW_NO_INSTALL_CLEANUP=1
  brew update && brew upgrade

  brew install bash zsh
  brew install curl git

  brew install bat prettyping diff-so-fancy htop fd fzf direnv
  brew install reattach-to-user-namespace

  brew install rust go node python
  # development tools
  # llvm depends on python3
  brew install openssl@3 xz z3 zstd cmake ninja swig llvm lld
  brew install luarocks composer
  brew install universal-ctags git-flow gh
  brew install shellcheck
  brew install tmux tmuxinator

  Install3rdDeps
  brew install vim neovim neovim-remote

  brew install --cask iterm2
  printf "addiontal config for iterm2 ...\n"
  printf "iTerm2 need to set both the Regular font and the Non-ASCII Font in 'iTerm > Preferences > Profiles > Text' to use a patched font.\n"

  brew install --cask google-chrome
  brew install --cask visual-studio-code
  brew install --cask zed

  brew cleanup
}
UninstallPackages() {
  brew uninstall --cask zed
  brew uninstall --cask visual-studio-code
  brew uninstall --cask google-chrome
  brew uninstall --cask iterm2

  brew uninstall neovim-remote neovim vim
  Uninstall3rdDeps
  brew uninstall tmuxinator tmux
  brew uninstall shellcheck
  brew uninstall gh git-flow universal-ctags
  brew uninstall composer luarocks
  brew uninstall lld llvm swig openssl@3 ninja cmake zstd z3 xz
  brew uninstall python node go rust

  brew uninstall reattach-to-user-namespace
  brew uninstall direnv fzf fd htop diff-so-fancy prettyping bat

  brew uninstall git curl
  # DON'T remove bash/zsh, which disable other user's login

  brew cleanup
}

# -----------------------------------------------------------------------------
# export functions
# -- InstallPrerequisites
# -- InstallPackages
# -- UninstallPackages
