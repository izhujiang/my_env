#!/bin/sh
set -u

SYSOS=$(uname -s)
# -----------------------------------------------------------------------------
SetupZsh() {
  # don't override local config files if already exist
  for CFG_FILE in .bashrc .zshrc; do
    [ -e "${HOME}/${CFG_FILE}.local" ] || cp ../dotfiles/${CFG_FILE}.local "${HOME}/${CFG_FILE}.local"
  done

  for CFG_FILE in .bash_profile .bashrc .bash_logout; do
    [ -e "${HOME}/${CFG_FILE}" ] || cp ../dotfiles/${CFG_FILE} "${HOME}/${CFG_FILE}"
  done

  for CFG_FILE in .zshenv .zprofile .zshrc .zlogin .zlogout; do
    [ -e "${HOME}/${CFG_FILE}" ] || cp ../dotfiles/${CFG_FILE} "${HOME}/${CFG_FILE}"
  done

  # install zsh plugins
  export ZSH="${HOME}/.oh-my-zsh"
  export ZSH_CUSTOM="${ZSH}/custom"

  if [ -d "${ZSH}" ]; then
    return
  fi

  printf "Install oh-my-zsh and plugins for zsh ...\n"
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh) --skip-chsh --unattended --keep-zshrc"

  # manage zsh_plugins with zplug instead.
  for plugin in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    if [ ! -d "${ZSH_CUSTOM}"/plugins/${plugin} ]; then
      # git clone git://github.com/zsh-users/${plugin} "${ZSH_CUSTOM}"/plugins/${plugin}
      git clone https://github.com/zsh-users/${plugin}.git "${ZSH_CUSTOM}"/plugins/${plugin}
    else
      printf "update %s " $plugin
      cd "${ZSH_CUSTOM}"/plugins/${plugin} && git pull
      cd - || return
    fi
  done
}

# SwitchShell() {
#   [ -n "$1" ] && target_sh="$1" || target_sh="zsh"
#
#   if echo "$SHELL" | grep -q "$target_sh"; then
#     return
#   fi
#
#   # if current shell is not zsh, promote to change it into zsh.
#   printf "\nImportant! Changing shell\n"
#   printf "Current shell: %s.\n" "${SHELL}"
#   printf "Target shell: %s.\n" "${target_sh}"
#
#   # If you have sudo access, you can bypass the interactive prompt of chsh by using the usermod command,
#   # which typically doesn't ask for a user password if you've already authenticated sudo
#   # eval sudo usermod -s '$(grep "/${target_sh}" /etc/shells | tail -n1)' $USER &&
#
#   # bug: $(grep "${target_sh}" /etc/shells | tail -n1) -> /usr/bin/rbash instead /usr/bin/bash
#   eval chsh -s "$(grep "${target_sh}" /etc/shells | tail -n1)" &&
#     printf "Well done. Please re-login to make %s take effect. Enjoy your journey!\n" "$target_sh" ||
#     printf "Fail to switch into %s.\n" "$target_sh"
# }

SwitchShell() {
  [ -n "$1" ] && target_sh="$1" || target_sh="zsh"

  # if current shell is not zsh, promote to change it into zsh.
  printf "\nImportant! To change shell\n"
  printf "Current shell: %s.\n" "${SHELL}"
  printf "Target shell: %s.\n" "${target_sh}"
  printf "Use: \n"
  printf "  chsh -s path_to_${target_sh}: \n"
  printf "Re-login to make %s take effect. Enjoy your journey!\n" "$target_sh"
}

UnsetZsh() {
  printf "Uninstall oh-my-zsh and plugins for zsh ...\n"
  rm -rf "${HOME}/.oh-my-zsh"
  unset ZSH_CUSTOM
  unset ZSH

  for CFG_FILE in .inputrc .bash_profile .bashrc .bash_logout; do
    [ -e "${HOME}/${CFG_FILE}" ] && rm "${HOME}/${CFG_FILE}"
  done

  for CFG_FILE in .zlogin .zlogout .zprofile .zshenv .zshrc; do
    [ -e "${HOME}/${CFG_FILE}" ] && rm "${HOME}/${CFG_FILE}"
  done
}

InstallFonts() {
  # getnf, A better way to install Nerd Fonts
  if [ ! -x "${HOME}/.local/bin/getnf" ]; then
    [ -d "${HOME}/.local/bin" ] || mkdir -p "${HOME}/.local/bin"
    export PATH="${HOME}/.local/bin:$PATH"
    curl -fsSL https://raw.githubusercontent.com/getnf/getnf/main/install.sh | bash

    # install hack font or other fonts
    getnf -i Hack

    if [ "${SYSOS}" = "Darwin" ]; then
      printf "Addiontal config for Dawrin ...\n"
      printf "iTerm2 users need to set both the Regular font and the Non-ASCII Font in 'iTerm > Preferences > Profiles > Text' to use a patched font.\n"
    fi
  fi
}

SetupTmux() {
  if command -v tmux >/dev/null; then
    [ -e "${HOME}/.tmux.conf" ] || cp ../dotfiles/.tmux.conf "${HOME}/.tmux.conf"

    # Installs and loads tmux plugins.
    # https://github.com/tmux-plugins/tpm

    if [ ! -d "${HOME}"/.tmux/plugins/tpm ]; then
      git clone https://github.com/tmux-plugins/tpm "${HOME}"/.tmux/plugins/tpm
    else
      cd "${HOME}"/.tmux/plugins/tpm && git pull
      cd - || return
    fi

    [ -d "${HOME}/.config/tmuxinator" ] || mkdir -p "${HOME}/.config/tmuxinator"
    [ -e "${HOME}/.config/tmuxinator/dev.yml" ] || cp ../dotfiles/.config/tmuxinator/dev.yml "${HOME}/.config/tmuxinator/dev.yml"
  fi
}

UnsetTmux() {
  [ -d "${HOME}/.config/tmuxinator" ] && rm -rf "${HOME}/.config/tmuxinator"
  [ -d "${HOME}/.tmux" ] && rm -rf "${HOME}/.tmux"
  [ -f "${HOME}/.tmux.conf" ] && rm -f "${HOME}/.tmux.conf"
  rm -f "${HOME}/tmux*.log"
}
setupVims() {
  for CFG_FILE in .editorconfig .czrc .golangci.yml; do
    [ -e "${HOME}/${CFG_FILE}" ] || cp ../dotfiles/${CFG_FILE} "${HOME}/${CFG_FILE}"
  done

  if command -v vim >/dev/null; then
    # install vim plugins
    printf "Install vim plugins...\n"
    [ -h "${HOME}/.config/vim" ] || ln -s "${HOME}/repo/my_env/dotfiles/.config/vim" "${HOME}/.config/vim"

    # NOT good idea to install vim plugins here
    # vim -E +'silent! PlugInstall --sync' +qall
  fi

  if command -v nvim >/dev/null; then
    # install nvim plugins
    printf "setup neovim ...\n"

    [ -h "${HOME}/.config/nvim" ] || ln -s "${HOME}/repo/my_env/dotfiles/.config/nvim" "${HOME}/.config/nvim"

    if [ ! -d "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin" ]; then
      mkdir -p "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin"

      if [ -x "${HOMEBREW_PREFIX}/bin/brew" ]; then
        [ -x "${HOMEBREW_PREFIX}/bin/luarocks" ] && ln -s "${HOMEBREW_PREFIX}/bin/luarocks" "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/luarocks"
        [ -x "${HOMEBREW_PREFIX}/bin/lua" ] && ln -s "${HOMEBREW_PREFIX}/bin/lua" "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/lua"
      else
        [ -x /usr/bin/luarocks-5.1 ] && ln -s /usr/bin/luarocks-5.1 "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/luarocks"
        [ -x /usr/bin/lua ] && ln -s /usr/bin/lua "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/lua"
      fi
    fi

    # Any command can have a bang to make the command wait till it finished.
    # wait (sleep 30-60 seconds) until lazy.nvim and mason.nvim finishes installation, lazy.nvim and mason.nvim works simultaneously.
    # printf "run nvim --headless +Lazy! sync +q\n"
    # nvim --headless "+Lazy! sync" +30sleep +qa
  fi
}

unsetVims() {
  printf "remove vim/nvim plugins...\n"
  [ -d "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/" ] && (
    unlink "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/lua"
    unlink "${HOME}/.local/share/nvim/lazy-rocks/hererocks/bin/luarocks"
  )

  [ -d "${HOME}/.local/share/vim" ] && rm -rf "${HOME}/.local/share/vim"
  [ -d "${HOME}/.local/share/nvim" ] && rm -rf "${HOME}/.local/share/nvim"
  [ -d "${HOME}/.local/state/nvim" ] && rm -rf "${HOME}/.local/state/nvim"

  [ -h "${HOME}/.config/nvim" ] && unlink "${HOME}/.config/nvim"
  [ -h "${HOME}/.vim" ] && unlink "${HOME}/.vim"

  for CFG_FILE in .env .czrc .editorconfig .golangci.yml .gitconfig .zplug; do
    [ -e "${HOME}/${CFG_FILE}" ] && rm "${HOME}/${CFG_FILE}"
  done
}

setupOtherIDEs() {
  # command -v code >/dev/null 2>&1 || return 1

  if command -v code >/dev/null; then
    printf "Install extension for code ...\n"
    code --force --install-extension bmuskalla.vscode-tldr
    code --force --install-extension vscodevim.vim

    if [ "${SYSOS}" = "Darwin" ]; then
      # To enable key-repeating, ref https://github.com/VSCodeVim/Vim
      defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
    fi

    # TODO: install more extensions for vscode
    printf "Todo: install more extensions for vscode.\n"
  fi

  if command -v zde >/dev/null; then
    [ -h "${HOME}/.config/zed" ] || ln -s "${HOME}/repo/my_env/dotfiles/.config/zed" "${HOME}/.config/zed"
  fi
}

unsetOtherIDEs() {
  [ -d "${HOME}/.config/zed" ] && unlink "${HOME}/.config/zed"

  # TODO: vscode
}

setupGit() {
  [ -f "${HOME}/.gitconfig" ] && return

  # config git global settings.
  # git config --global core.editor vi
  # using system $VISUAL variable is better, which maybe nvim or nvr dynamically
  [ -n "$1" ] && user=$1 || user="Jiang Zhu"
  [ -n "$2" ] && email=$2 || email="m.zhujiang@gmail.com"

  printf "Config git for %s ...\n" "$user"

  git config --global user.name "$user"
  git config --global user.email "$email"

  git config --global core.pager "diff-so-fancy | less --tabs=4 -RFX"
  git config --global color.ui true
  git config --global color.ui true
  git config --global color.diff-highlight.oldNormal "red bold"
  git config --global color.diff-highlight.oldHighlight "red bold 52"
  git config --global color.diff-highlight.newNormal "green bold"
  git config --global color.diff-highlight.newHighlight "green bold 22"
  git config --global color.diff.meta "11"
  git config --global color.diff.frag "magenta bold"
  git config --global color.diff.commit "yellow bold"
  git config --global color.diff.old "red bold"
  git config --global color.diff.new "green bold"
  git config --global color.diff.whitespace "red reverse"
  git config --global diff-so-fancy.stripLeadingSymbols false
  git config --global diff-so-fancy.useUnicodeRuler false

  git config --global alias.st status
  git config --global alias.co checkout
  git config --global alias.ad add
  git config --global alias.ap 'add --patch'
  git config --global alias.ai 'add --interactive'
  git config --global alias.ci commit
  git config --global alias.br branch
  git config --global alias.ignore \
    '!gi() { curl -sL https://www.gitignore.io/api/$@ ;}; gi'
  git config --global alias.last 'log -1 HEAD'
  git config --global alias.unstage 'reset HEAD --'
  git config --global alias.sdiff '!'"git diff && git submodule foreach 'git diff'"
  git config --global alias.spush 'push --recurse-submodules=on-demand'
  git config --global alias.supdate 'submodule update --remote --merge'

  git config --global init.defaultBranch main

  git config --global merge.conflictstyle diff3
  git config --global merge.tool vimdiff
  git config --global merge.conflictstyle diff3
  git config --global mergetool.prompt false
  git config --global mergetool.keepBackup false

  git config --global diff.tool vimdiff
  git config --global diff.submodule log
  git config --global difftool.prompt false

  git config --global rerere.enabled true
  git config --global credential.helper cache

  # Both branch.autosetuprebase and pull.rebase control whether git pull uses rebase instead of merge, but they apply in different ways.
  # Setting	                          Scope	                            Applies To
  # branch.autosetuprebase always     Affects new branches only         New branches tracking a remote
  # pull.rebase true                  Affects all branches              All branches when using git pull

  # This setting determines whether new branches automatically inherit the rebase behavior when tracking a remote branch.
  git config --global branch.autosetuprebase always
  # This setting controls the default behavior of git pull for all branches.
  git config --global pull.rebase true
  #
  # git config --global http.sslVerify true
}

unsetGit() {
  for CFG_FILE in .gitconfig*; do
    [ -e "${HOME}/${CFG_FILE}" ] && rm "${HOME}/${CFG_FILE}"
  done
}
SetupUserEnv() {
  printf "Setup user %s's IDEs.\n" "$(whoami)"
  setupGit "Jiang Zhu" "m.zhujiang@gmail.com"
  setupVims
  setupOtherIDEs
}

UnsetUserEnv() {
  printf "Cleanup user %s's IDEs.\n" "$(whoami)"
  unsetOtherIDEs
  unsetVims
  unsetGit
}

# -----------------------------------------------------------------
# export functions
# SetupZsh
# SwitchShell
# UnsetZsh
# InstallFonts
# SetupTmux
# UnsetTmux
#
# SetupUserEnv
# UnsetUserEnv
