#!/bin/sh
# set -eux
set -u
# for debug: print command before execute it
# set -x
# enable to exit when errors occur.
# set -euxo pipefail
SYSOS=$(uname -s)

helpme() {
  printf "Install all in one:
  ./my_env.sh [all]

install prerequisites only:
-- specify 'Homebrew' option on Linux to install 'HomebrewOnLinux' when running supported Linux distros
  ./my_env.sh prerequisites [Homebrew]

install packages and IDEs:
  ./my_env.sh install

clean IDE and uninstall packages:
  ./my_env.sh clean

hlep:
  ./my_env.sh [help|-h]
"
}

InstallPackagesAndIDEs() {
  InstallPackages

  InstallFonts
  SetupZsh
  SetupTmux
  SetupUserEnv
  SwitchShell "zsh"
}

UninstallPackagesAndIDEs() {
  UnsetUserEnv
  UnsetTmux
  UnsetZsh
  # keep fonts
  UninstallPackages
  SwitchShell "bash"
}

# entry of main script
printf "Checking system: %s ...\n" "$SYSOS"

# export XDG_CONFIG_HOME="${HOME}/.config"
# export XDG_CACHE_HOME="${HOME}/.cache"
# export XDG_DATA_HOME="${HOME}/.local/share"
# export XDG_STATE_HOME="${HOME}/.local/state"

if [ "${SYSOS}" = "Darwin" ]; then
  . ./pm_macos.sh
elif [ "${SYSOS}" = "Linux" ]; then
  . ./pm_linux.sh
elif [ "${SYSOS}" = "FreeBSD" ]; then
  . ./pm_unix.sh
fi
. ./pm_user.sh

if [ $# -eq 0 ] || [ "$1" = "all" ]; then
  printf "Install packages and IDEs...\n"
  InstallPrerequisites
  InstallPackagesAndIDEs
else
  case $1 in
  "prerequisites")
    printf "Install prerequisites ...\n"
    InstallPrerequisites
    ;;
  "install")
    printf "Install packages and setup IDEs ...\n"
    InstallPackagesAndIDEs
    ;;
  "clean")
    printf "Clean IDEs and uninstall packages ...\n"
    UninstallPackagesAndIDEs
    UninstallPrerequisites
    ;;
  "help" | "-help" | "--help" | "-h")
    helpme
    ;;
  *)
    printf "Unknown command: %s\n" "$1"
    help
    ;;
  esac
fi
