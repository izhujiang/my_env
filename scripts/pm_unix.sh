#!/bin/sh
# set -eux
set -u

# FreeBSD
SYSOS=$(uname -s)

[ -f /etc/os-release ] && . /etc/os-release || . /usr/lib/os-release

OS_NAME="$NAME"
OS_PRETTY_NAME="$PRETTY_NAME"

. ./pm_extended.sh

checkSystemInfo() {
  # 0. checking system info before installation.
  printf "Checking system info before installation...\n"


  # check if sudo, zsh, openssh exist
  # else promt to contact system adminitor
}


# run as root
installPrerequisitesFreeBSD() {
  pkg update && pkg upgrade
  pkg install -y sudo bash zsh

  printf "add {username} to file '/usr/local/etc/sudoers'.\n"
  printf "# Uncomment to allow members of group wheel to execute any command\n"
  printf "# \%wheel ALL=(ALL:ALL) ALL \n"
  printf "Add {username} to wheel group: \n"
  printf "  pw group mod wheel -m {username} \n"
}


installPackagesWithPkg() {
  sudo pkg install -y  curl git
  sudo pkg install -y  openssl unzip gzip xclip fd ripgrep fzf
  sudo pkg install -y  go gopls python3
  sudo pkg install -y  node npm
  Install3rdDeps

  sudo pkg install -y  vim
}
uninstallPackagesWithPkg() {
  sudo pkg uninstall -y vim
  sudo pkg uninstall -y npm node
  sudo pkg uninstall -y python3 gopls go
  Uninstall3rdDeps

  sudo pkg uninstall -y fzf ripgrep fd xclip gzip unzip openssl
  sudo pkg uninstall -y git curl
}


InstallPrerequisites() {
  checkSystemInfo || return

  if command -v pkg; then
    # "Debian/Ubuntu (apt)"
    installPackagesWithPkg
  fi
}

InstallPackages() {
  printf "Install packages on %s.\n" "$OS_NAME"
  if [ "$SYSOS" = "FreeBSD" ]; then
    if command -v pkg; then
      installPackagesWithPkg
    else
      printf "Not yet implemented: uninstall packages on OS (%s)\n" "$SYSOS"
    fi
  fi
}

UninstallPackages() {
  printf "Uninstall packages on %s(%s) .\n" "$SYSOS" "$OS_NAME"

  if [ "$SYSOS" = "FreeBSD" ]; then
      if command -v pkg; then
        uninstallPackagesWithApk
      else
        printf "Not yet implemented: uninstall packages on OS (%s).\n" "$OS_PRETTY_NAME"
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
