#!/bin/sh
# set -eux
set -u

SYSOS=$(uname -s)
DISTRO=""

[ -f /etc/os-release ] && . /etc/os-release || . /usr/lib/os-release

OS_NAME="$NAME"
OS_ID="$ID"
# OS_ID_LIKE=${ID_LIKE}
OS_PRETTY_NAME="$PRETTY_NAME"

printf "OS_NAME=%s\n" "$NAME"
printf "OS_ID=%s\n" "$ID"
printf "OS_PRETTY_NAME=%s\n" "$PRETTY_NAME"

# These are just locale warnings from your system - they're harmless and won't affect functionality.
# The system is trying to use the en_US.UTF-8 locale, but it's not installed or properly configured.
# Quick fix (suppress warnings):
export LC_ALL=C

HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew"

. ./pm_extended.sh

# checkOsDistro() {
#   # printf "Checking OS distro.\n"
#   if [ "${SYSOS}" = "Linux" ]; then
#     if grep -Eq "CentOS" /etc/issue || grep -Eq "CentOS" /etc/*-release; then
#       DISTRO='CentOS'
#     elif grep -Eq "Red Hat Enterprise Linux Server" /etc/issue || grep -Eq "Red Hat Enterprise Linux Server" /etc/*-release; then
#       DISTRO='RHEL'
#     elif grep -Eq "Fedora" /etc/issue || grep -Eq "Fedora" /etc/*-release; then
#       DISTRO='Fedora'
#     elif grep -Eq "Debian" /etc/issue || grep -Eq "Debian" /etc/*-release; then
#       DISTRO='Debian'
#     elif grep -Eq "Ubuntu" /etc/issue || grep -Eq "Ubuntu" /etc/*-release; then
#       DISTRO='Ubuntu'
#     elif grep -Eq "Raspbian" /etc/issue || grep -Eq "Raspbian" /etc/*-release; then
#       DISTRO='Raspbian'
#     elif grep -Eq "Arch" /etc/issue || grep -Eq "Arch" /etc/*-release; then
#       DISTRO='Arch'
#     elif grep -Eq "Alpine" /etc/issue || grep -Eq "Alpine" /etc/*-release; then
#       DISTRO='Alpine'
#     else
#       DISTRO='unknow'
#       printf "%s is not supported now.\n" "${SYSOS}"
#       false
#     fi
#   else
#     printf "%s is not supported now.\n" "${SYSOS}"
#     false
#   fi
#   printf "OS distro: %s - %s.\n" "${SYSOS}" "${DISTRO}"
# }
# checkOsdistro when the script is loaded
# checkOsDistro

checkSystemInfo() {
  # 0. checking system info before installation.
  printf "Checking system info before installation...\n"

  # mem_total_kb=$(grep MemTotal /proc/meminfo | awk '{print $2}')
  # if grep and awk are not available

  # Read the file and parse with shell built-ins
  while read -r line; do
    case "$line" in
    MemTotal:*)
      # Remove 'MemTotal:' prefix and whitespace
      mem_total_kb=${line#MemTotal:}
      mem_total_kb=${mem_total_kb%% kB}
      mem_total_kb=${mem_total_kb## }
      break
      ;;
    esac
  done </proc/meminfo

  mem_total_mb=$((mem_total_kb / 1024))
  if [ $mem_total_mb -lt 2048 ]; then
    # 4G+ is needed to cargo install uv
    printf "memory size must largger than 2GB, recommend 4G+.\n"
    false
  fi

  # TODO: check free storage 32G minimum
}

installHomebrewOnLinux() {
  [ -d "${HOMEBREW_PREFIX}/bin" ] || (
    # install Homebrew without interactive prompts
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  )

  if [ -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
     echo "$PATH" | grep -q "${HOMEBREW_PREFIX}/bin" || export PATH="${HOMEBREW_PREFIX}/bin:${PATH}"
  fi
}

installPrerequisitesDebian() {
  # curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | sudo apt-key add -
  # sudo add-apt-repository -y "deb https://dl.yarnpkg.com/debian/ stable main"

  sudo apt update -y && sudo apt upgrade -y
  sudo apt install build-essential procps curl file git zsh
}

installPrerequisitesFedora() {
  sudo dnf group -y install development-tools
  sudo dnf install -y procps-ng curl file zsh
  # uv binary is looking for libbz2.so.1.0, which is missing in current version of Fedora
  # sudo ln -s /usr/lib64/libbz2.so.1.0.8 /usr/lib64/libbz2.so.1.0
}

installPrerequisitesArch() {
  command -v sudo || (
    printf " - Switch into root:\n"
    printf "    su \n"
    printf " - Synchronize packages database and upgrade system.\n"
    printf "    pacman -Syu \n"
    # printf "pacman -Fy \n"

    # if haven’t updated the system in a while then it’s quite likely that there are some out-of-date keys that cause errors during the update.
    # . To get around that issue do the following:
    # . Update the package database with sudo pacman -Syy.
    # . Install the latest version of the archlinux-keyring package with sudo pacman -S archlinux-keyring.
    # . Update your gpg keys with sudo pacman-key --refresh-keys. This will take quite a while to finish.
    # . Run your regular system update with sudo pacman -Suy.
    printf " - Install sudo and shadow (user, group and password management tools):\n"
    printf "    pacman -S sudo shadow.\n"
    printf " - Add a user:.\n"
    printf " -  useradd -m {username}\n"
    printf " -  usermod -aG wheel {username}\n"
    printf " - Modify /etc/sudoers file, uncomment:\n"
    printf "    %wheel ALL=(ALL:ALL) ALL\n"

    printf " - Enable and start sshd(openssh).\n"
    printf "    systemctl status sshd \n"
    printf "    systemctl enable sshd \n"
    printf "    systemctl start sshd \n"
    exit 1
  )

  # Starting full system upgrade,
  sudo pacman -Syu --noconfirm
  # and install essential packages
  sudo pacman -S --needed --noconfirm base-devel procps-ng curl file git zsh
}

installPrerequisitesAlpine() {
  printf "allow members of the wheel group to use root privileges with doas (/etc/doas.d/doas.conf).\n"
  # Upgrading Alpine Linux to a new release branch
  printf "Important: update repository manually using command:
  doas sed -i -e 's/v3.22/v3.23/g' /etc/apk/repositories
"
  # doas sed -i -e 's/v3.22/v3.23/g' /etc/apk/repositories

  # not good idea to use latest-stable version
  # or edit /etc/apk/repositories file as:
  printf "Or update /etc/apk/repositories file directly with:
  http://dl-3.alpinelinux.org/alpine/latest-stable/main
  http://dl-3.alpinelinux.org/alpine/latest-stable/community
"
  if [ -x "/bin/sed" ]; then
    doas sed -i 's|^#\s*\(.*community\)|\1|' /etc/apk/repositories
  else
    printf "Important: Uncomment community repository manually before installation."
    false
  fi

  doas apk update
  # upgrade Alpine Linux Package Manager
  doas apk add --upgrade apk-tools
  doas apk upgrade --available

  # https://wiki.alpinelinux.org/wiki/Setting_up_a_new_user
  # setup-user

  # alpine does not support brew yet.

  printf "
Note: All services that have been upgraded need to be restarted, to begin using the upgraded version.
If the kernel is upgraded, it's required to reboot to begin using the upgraded version:
  doas sync
  doas reboot
"

  # some versions of curl use c-ares for DNS resolution instead of the system's standard resolver.
  # c-ares is an asynchronous DNS library, and it's having trouble resolving the hostname even though the system resolver (used by nslookup and ping) works fine.
  # solutions:
  # Option 1: Force curl to use the system resolver
  #     curl --dns-servers 8.8.8.8 www.google.com
  # Option 2: Create an alias (add to ~/.profile or ~/.bashrc):
  #     alias curl='curl --dns-servers 8.8.8.8'
  # Option 3: Set it in a config file (~/.curlrc):
  # (best option. but git, which depends on curl, fails on arm64)
  #   echo "dns-servers = 8.8.8.8" >~/.curlrc

  # NOT a good idea to modify '/etc/resolv.conf' which is automatically generated
  # configure curl and Git use public dns-server in /etc/resolv.conf
  # doas sh -c 'cp /etc/resolv.conf /etc/resolv.conf.backup && sed -i "1i nameserver 8.8.8.8\nnameserver 8.8.4.4" /etc/resolv.conf'
  # doas chattr +i /etc/resolv.conf
  #
  # so for alpine on vmware, change the default network setting (network adapter) to use 'Bridged Networking'
  printf "For alpine arm64 on vmware, change the default network setting (network adapter) to use 'Bridged Networking'"
}

installPackagesWithApt() {
  sudo apt install -y file procps curl git
  sudo apt install -y xclip ack bat fd fzf openssl
  sudo apt install -y build-essential
  sudo apt install -y cmake autoconf ninja-build
  sudo apt install -y gettext unzip libpcre3
  sudo apt install -y apt-transport-https ca-certificates gnupg-agent software-properties-common
  sudo apt install -y libtool libtool-bin libreadline-dev libsqlite3-dev libssl-dev libluajit-5.1-dev
  sudo apt install -y libpcre3-dev libssl-dev libbz2-dev zlib1g-dev libgd-dev libffi-dev
  sudo apt install -y clangd python3 golang-go nodejs
  sudo apt install -y spell shellcheck
  sudo apt install -y git-flow gh prettyping jq
  sudo apt install -y tmux
  Install3rdDeps

  # to ensure LuaJIT is installed and properly configured before building Neovim from source.
  # sudo apt install -y build-essential cmake libtool-bin ninja-build gettext curl unzip git libluajit-5.1-dev
  # TODO:
  # build latest version of vim and nvim from source

}

uninstallPackagesWithApt() {
  sudo apt uninstall tmux
  sudo apt uninstall git-flow gh prettyping jq
  sudo apt uninstall spell shellcheck

  sudo apt uninstall clangd python3 golang-go nodejs
  sudo apt uninstall libpcre3-dev libssl-dev libbz2-dev zlib1g-dev libgd-dev libffi-dev

  sudo apt uninstall libtool libtool-bin libreadline-dev libsqlite3-dev libssl-dev libluajit-5.1-dev
  sudo apt uninstall apt-transport-https ca-certificates gnupg-agent software-properties-common

  sudo apt uninstall gettext unzip libpcre3
  sudo apt uninstall cmake autoconf ninja-build

  sudo apt uninstall build-essential
  sudo apt uninstall openssl fzf fd bat ack xclip
  sudo apt uninstall file procps curl git
}

# Lite version of WithApt for Raspbian
installPackagesWithAptLite() {
  sudo apt install -y curl git
  sudo apt install -y xclip fd fzf openssl
  sudo apt install -y build-essential
  sudo apt install -y cmake autoconf
  sudo apt install -y libtool libtool-bin libreadline-dev libsqlite3-dev libssl-dev libbz2-dev zlib1g-dev libffi-dev
  sudo apt install -y python3 python3-dev
  sudo apt install -y golang-go
  sudo apt install -y vim
}

uninstallPackagesWithAptLite() {
  sudo apt uninstall vim
  sudo apt uninstall golang-go
  sudo apt uninstall python3-dev python3
  sudo apt uninstall libtool libtool-bin libreadline-dev libsqlite3-dev libssl-dev libbz2-dev zlib1g-dev libffi-dev
  sudo apt uninstall autoconf cmake
  sudo apt uninstall build-essential
  sudo apt uninstall openssl fzf fd xclip
  sudo apt uninstall git curl
}

# apk for alpine linux
installPackagesWithApk() {
  doas apk add bash zsh shadow file curl git
  doas apk add openssl unzip gzip xclip bat fd ripgrep fzf zoxide

  doas apk add build-base cmake linux-headers gcompat
  doas apk add rust cargo go gopls python3
  doas apk add shellcheck jq
  doas apk add vim vim-doc
  doas apk add luajit-dev luarocks neovim
  # -------------------------------------------------------------------------
  # Required Build Dependencies for build python3 via pyenv install
  # build-base make g++ cmake and *-dev
  # GNU C Library compatibility layer for musl (for )
  # build-base cmake linux-headers gcompat
  # util-linux-dev zlib-dev bzip2-dev xz-dev libffi-dev ncurses-dev readline-dev
  # openssl-dev gdbm-dev libnsl-dev gettext-dev

  # Alpine uses musl libc instead of glibc.
  # • Alpine uses musl libc, which is lightweight and optimized for minimal environments.
  #   However, it lacks certain symbols and functionality provided by glibc.
  # • The language_server_linux_arm binary is compiled for glibc-based systems
  #   and tries to use features not available in musl libc.

  # codeium (.cache/nvim/codeium/bin/1.20.9/language_server_linux_arm) have been
  # built for a glibc-based system, which causes compatibility issues. gcompat
  # provides basic glibc compatibility on Alpine.
}
uninstallPackagesWithApk() {
  doas apk del neovim luarocks luajit-dev
  doas apk del vim-doc vim
  doas apk del jq shellcheck
  doas apk del python3 gopls go cargo rust
  doas apk del gcompat linux-headers cmake build-base
  doas apk del zoxide fzf ripgrep fd bat xclip gzip unzip openssl
  doas apk del git curl file
}

# Lite with apk for alpine linux
installPackagesWithApkLite() {
  doas apk add bash zsh shadow file curl git
  doas apk add openssl unzip gzip xclip bat fd ripgrep fzf zoxide

  doas apk add build-base cmake linux-headers gcompat
  doas apk add rust cargo go gopls python3
  doas apk add shellcheck
  doas apk add vim vim-doc luarocks neovim
}
uninstallPackagesWithApkLite() {
  doas apk del vim-doc vim
  doas apk del shellcheck
  doas apk del python3 gopls go
  doas apk del gcompat linux-headers cmake build-base
  doas apk del zoxide fzf ripgrep fd bat xclip gzip unzip openssl
  doas apk del git curl file
}

installPackagesWithPacman() {
  sudo pacman -S --needed --noconfirm cmake
  # sudo pacman -S --needed --noconfirm openssl
  sudo pacman -S --needed --noconfirm bat htop fd fzf xclip openssl
  sudo pacman -S --needed --noconfirm xz z3 zstd unzip gzip
  sudo pacman -S --needed --noconfirm jq direnv prettyping diff-so-fancy
  sudo pacman -S --needed --noconfirm ninja swig universal-ctags
  # llvm include clangd
  # sudo pacman -S --needed --noconfirm shellcheck
  sudo pacman -S --needed --noconfirm python llvm lld go luarocks
  [ -d "${HOME}/.cargo" ] || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --default-toolchain stable -y

  [ -d "${HOME}/.nvm" ] || (
    # Download and install nvm:
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    # in lieu of restarting the shell
    . "${HOME}/.nvm/nvm.sh"
    nvm install node # latest version
    node -v          # Should print "v24.13.0".
    npm -v           # Should print "11.6.2".
  )

  Install3rdDeps

  sudo pacman -S --needed --noconfirm vim neovim
  sudo pacman -S --needed --noconfirm tmux

}

uninstallPackagesWithPacman() {

  sudo pacman -R --noconfirm tmux
  sudo pacman -R --noconfirm neovim vim

  Uninstall3rdDeps

  nvm uninstall node
  nvm_dir="${NVM_DIR:-~/.nvm}"
  nvm unload
  rm -rf "$nvm_dir"

  rustup self uninstall
  sudo pacman -R --noconfirm luarocks go lld llvm python
  # sudo pacman -R --noconfirm shellcheck
  sudo pacman -R --noconfirm universal-ctags swig ninja
  sudo pacman -R --noconfirm diff-so-fancy prettyping direnv jq
  sudo pacman -R --noconfirm gzip unzip zstd z3 xz
  sudo pacman -R --noconfirm xclip fzf fd htop bat
  # sudo pacman -R --unneeded --noconfirm openssl
  sudo pacman -R --noconfirm cmake
  sudo pacman -S
}

installPackagesWithHomebrewOnLinux() {
  brew install curl git
  # openssl@3 zstd -- required by bat, curl, cyrus-sasl, git, krb5, libgit2, libngtcp2, libssh2 and openldap
  brew install cmake xz z3 ninja swig
  brew install bat prettyping diff-so-fancy htop fd fzf jq direnv
  # "$(brew --prefix)/opt/fzf/install" --all

  brew install universal-ctags git-flow gh
  brew install shellcheck

  # llvm include clangd
  brew install python llvm lld go node luarocks
  # brew install rust
  # uv install by cargo will miss /usr/lib64/libbz2.so.1.0 on Fedora 43
  [ -d "${HOME}/.cargo" ] || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --default-toolchain stable -y
  Install3rdDeps

  brew install vim neovim neovim-remote
  brew install tmux tmuxinator

  # add extra packages
  brew cleanup
}
uninstallPackagesWithHomebrewOnLinux() {
  brew uninstall tmuxinator tmux
  brew uninstall neovim-remote neovim vim
  Uninstall3rdDeps

  # brew uninstall rust
  rustup self uninstall
  brew uninstall shellcheck
  brew uninstall luarocks node go lld llvm python
  brew uninstall gh git-flow universal-ctags
  brew uninstall direnv jq fzf fd htop diff-so-fancy prettyping bat
  brew uninstall swig ninja z3 xz cmake
  brew uninstall git curl

  brew cleanup
}

# ------------------------------------------------------------------------------
InstallPrerequisites() {
  checkSystemInfo || return

  # -- Homebrew on Linux
  # The installation script installs Homebrew to /home/linuxbrew/.linuxbrew using sudo.
  # See Support Tiers for the full list of Linux requirements.
  #  . Debian or Ubuntu
  #  . Fedora
  #  . CentOS Stream or RHEL
  #  . Arch Linux
  #  -- otherwise, use builtin package manager
  if command -v apt; then
    # "Debian/Ubuntu (apt)"
    installPrerequisitesDebian
    grep -Eq "Raspbian" /etc/issue || installHomebrewOnLinux

  elif command -v dnf; then
    # "Fedora/RHEL 8+ (dnf)"
    installPrerequisitesFedora
    installHomebrewOnLinux

  elif command -v yum; then
    # "CentOS/RHEL (yum)"
    # TODO: dnf or yum ?
    # ref: https://docs.brew.sh/Homebrew-on-Linux
    #
    sudo dnf group install 'Development Tools'
    sudo dnf install procps-ng curl file zsh

    installHomebrewOnLinux

  elif command -v pacman; then
    # "Arch (pacman)"
    installPrerequisitesArch

    # Option (homebrew): build source via homebrew cause need more memories
    # installHomebrewOnLinux

  elif command -v apk; then
    # "Alpine (apk)"
    installPrerequisitesAlpine
  else
    # elif  command -v zypper ; then
    # command -v zypper && echo "openSUSE (zypper)"

    printf "Distro: %s is not supported.\n" "$OS_PRETTY_NAME"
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

  # if command -v apt; then
  #   # "Debian/Ubuntu (apt)"
  # elif command -v dnf; then
  #   # "Fedora/RHEL 8+ (dnf)"
  # elif command -v yum; then
  #   sudo dnf group install 'Development Tools'
  #   sudo dnf install procps-ng curl file zsh
  # elif command -v pacman; then
  #   # "Arch (pacman)"
  # elif command -v apk; then
  #   # "Alpine (apk)"
  # else
  #   # elif  command -v zypper ; then
  #   # command -v zypper && echo "openSUSE (zypper)"
  # fi
}

InstallPackages() {
  printf "Install packages on %s.\n" "$OS_NAME"
  if [ "$SYSOS" = "Linux" ]; then
    if [ -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
      export PATH="${HOMEBREW_PREFIX}/bin:${PATH}"
      installPackagesWithHomebrewOnLinux
    else
      if command -v apt; then
        grep -Eq "Raspbian" /etc/issue && installPackagesWithAptLite || installPackagesWithApt

      elif command -v pacman; then
        installPackagesWithPacman

      elif command -v apk; then
        installPackagesWithApk

        # elif  command -v dnf ; then
        # echo "Fedora/RHEL 8+ (dnf)"
        # elif  command -v yum ; then
        # echo "CentOS/RHEL (yum)"
        # elif  command -v zypper ; then
        # echo "openSUSE (zypper)"
      else
        printf "Not yet implemented: uninstall packages on OS (%s) - Distro (%s)\n" "$SYSOS" "$OS_PRETTY_NAME"

      fi
    fi
  fi
}

UninstallPackages() {
  printf "Uninstall packages on %s(%s) .\n" "$SYSOS" "$OS_NAME"

  if [ "$SYSOS" = "Linux" ]; then
    if [ -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
      uninstallPackagesWithHomebrewOnLinux
    else
      if command -v apt; then
        grep -Eq "Raspbian" /etc/issue && uninstallPackagesWithAptLite || uninstallPackagesWithApt

      elif command -v pacman; then
        uninstallPackagesWithPacman

      elif command -v apk; then
        uninstallPackagesWithApk

        # elif  command -v dnf ; then
        # echo "Fedora/RHEL 8+ (dnf)"
        # elif  command -v yum ; then
        # echo "CentOS/RHEL (yum)"
        # elif  command -v zypper ; then
        # echo "openSUSE (zypper)"
      else
        printf "Not yet implemented: uninstall packages on OS (%s) - Distro (%s).\n" "$SYSOS" "$OS_PRETTY_NAME"
      fi
    fi
  else
    printf "%s not supported yet." "$SYSOS"
  fi
}

# -----------------------------------------------------------------------------
# export functions
# -- InstallPrerequisites
# -- InstallPackages
# -- UninstallPackages
