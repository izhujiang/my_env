#!/bin/sh
# set -eux
set -u
# for debug: print command before execute it
# set -x
# enable to exit when errors occur.
# set -euxo pipefail

echo "$PATH" | grep -q "${HOME}/.local/bin" || export PATH="${HOME}/.local/bin:${PATH}"
# set $GOPATH if not exist
export GOPATH="${GOPATH:-${HOME}/go}"
echo "$PATH" | grep -q "${GOPATH}/bin" || export PATH="${GOPATH}/bin:${PATH}"
echo "$PATH" | grep -q "${HOME}/.cargo/bin" || export PATH="${HOME}/.cargo/bin:${PATH}"

# 3rd-packages -----------------------------------------------------------------------------
installRustPackages() {
  command -v cargo && (
    printf "Install 3d-party packages for rust ...\n"

    # Tell Cargo to use a different temporary directory,
    # avoid exceeding disk quota: /tmp is mounted as a tmpfs (RAM-based filesystem)
    export TMPDIR="${HOME}/tmp"
    mkdir -p "${HOME}/tmp"

    cargo install tlrc
    cargo install ripgrep
    cargo install zoxide
    # cargo install tree-sitter-cli
    cargo install selene
    cargo install stylua
    cargo install uv
  )
}

uninstallRustPackages() {
  command -v cargo && (
    printf "Uninstall 3d-party packages for rust ...\n"
    # Mason don't support selene on alpine
    cargo uninstall uv
    cargo uninstall stylua
    cargo uninstall selene
    # cargo uninstall tree-sitter-cli
    cargo uninstall zoxide
    cargo uninstall ripgrep
    cargo uninstall tlrc

    # rm -rf "${HOME}/.cargo"
    [ -d "${HOME}/.cargo" ] && rm -rf "${HOME}/.cargo"
  )
}
installGolangPackages() {
  command -v go && (
    # fix issure: cannot use path@version syntax in GOPATH mode
    export GO111MODULE=on

    printf "Install tools and binaries to GOPATH: %s for golang ...\n" "${GOPATH}"
    # developer tooling dependencies, use to assist with development, testing, build, or deployment
    #   - staticcheck for static code analysis
    #   - govulncheck for vulnerability scanning
    #   - air for live-reloading applications
    #   - ...
    #   see: go tool management (manage developer tools: https://www.alexedwards.net/blog/how-to-manage-tool-dependencies-in-go-1.24-plus)

    # ref: https://pkg.go.dev/golang.org/x
    # Go ships with a number of builtin tools, and additional tools may be defined in the go.mod of the current module
    go install golang.org/x/tools/...@latest
    # golang.org/x/tools/gopls module, whose root package is a language-server protocol (LSP) server for Go.
    go install golang.org/x/tools/gopls/...@latest
    go install golang.org/x/pkgsite/...@latest
    # vulnerability management includes tooling for analyzing your codebase and binaries to surface known vulnerabilities in your dependencies.
    go install golang.org/x/vuln/...@latest

    # for none-ls
    go install github.com/davidrjenni/reftools/...@latest
    go install github.com/fatih/gomodifytags@latest
    go install github.com/josharian/impl@latest

    go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest
    go install github.com/go-delve/delve/cmd/dlv@latest   # dlv for debugging
    go install github.com/air-verse/air@latest            # Live reload for Go apps
    go install github.com/goreleaser/goreleaser/v2@latest # a release automation tool, supports Go, Rust, Zig, and TypeScript

    # go install github.com/junegunn/fzf@latest
    go install github.com/jesseduffield/lazygit@latest

    go install mvdan.cc/sh/v3/cmd/shfmt@latest                  # shell formater
    go install github.com/mrtazz/checkmake/cmd/checkmake@latest # experimental linter/analyzer for Makefiles
    go install github.com/client9/misspell/cmd/misspell@latest  # correct commonly misspelled English words in source files
  )
}

uninstallGolangPackages() {
  command -v go && (
    printf "Uninstall golang tools and packages: %s...\n" "${GOPATH}"
    # rm ${GOPATH}/bin/${file}
    go clean -cache

    [ -d "$GOPATH" ] && (
      find "${GOPATH}/pkg/mod" -type d -exec chmod +w {} \;
      rm -rf "$GOPATH"
    )
    [ -d "${HOME}/.config/go" ] && rm -rf "${HOME}/.config/go"
  )
}

installNodejsPackages() {
  command -v npm && (
    # install node.js 3d party packages
    printf "Install nodejs 3d-party packages ...\n"

    # printf "change npm global repository, which might not accessible ...\n"
    npm config set prefix "${HOME}/.local"
    [ -d "${HOME}/.local/lib" ] || mkdir -p "${HOME}/.local/lib"

    # npm install -g npm
    npm install -g typescript
    npm install -g typescript-language-server
    npm install -g bash-language-server
    npm install -g pyright # python lsp
    npm install -g @biomejs/biome
    npm install -g @commitlint/cli @commitlint/config-conventional
    npm install -g markdownlint-cli2

    npm install -g neovim
    # npm install -g lighthouse
    # npm install -g commitizen conventional-changelog cz-conventional-changelog

    # @microsoft/inshellisense # IDE style command line auto complete by microsoft
    #  git commit message guidelines:
    # https://gist.github.com/abravalheri/34aeb7b18d61392251a2
    # https://github.com/commitizen/cz-cli
  )
}

uninstallNodejsPackages() {
  command -v npm && (
    # install node.js 3d party packages
    printf "Uninstall nodejs 3d-party packages ...\n"
    npm uninstall -g neovim

    npm uninstall -g markdownlint-cli2
    npm uninstall -g @commitlint/cli @commitlint/config-conventional
    npm uninstall -g @biomejs/biome
    npm uninstall -g pyright
    npm uninstall -g bash-language-server
    npm uninstall -g typescript-language-server
    npm uninstall -g typescript

    # npm uninstall -g commitizen conventional-changelog cz-conventional-changelog
    # npm uninstall -g lighthouse
    # npm uninstall -g eslint js-beautify
    # npm uninstall -g serve

    # rm -rf "${HOME}/.npm"
    [ -d "${HOME}/.npm" ] && rm -rf "${HOME}/.npm"
  )
}

installPythonPackages() {
  # install python 3rd party packages
  # python3 -m ensurepip --upgrade
  # python3 -m pip install --upgrade pip
  command -v uv && (
    printf "Install 3d-party packages for python...... \n"

    # Install globally.
    uv tool install ruff@latest
    uv tool install debugpy@latest
    uv tool install cmake-language-server@latest
  )
}
uninstallPythonPackages() {
  command -v uv && (
    # uninstall python 3rd party packages
    printf "uninstall 3d-party packages for python...... \n"
    uv tool uninstall cmake-language-server
    uv tool uninstall debugpy
    uv tool uninstall ruff
  )
}
installRubyPackages() {
  # install gem 3d party packages
  printf "Install 3d-party packages for ruby ...\n"
  # gem install html2haml
  # gem install sass

  # ruby provider for neovim
  # gem install neovim
}
uninstallRubyPackages() {
  printf "uninstall 3d-party packages for ruby ...\n"
}

installOtherPackages() {
  # Make sure you have GitHub CLI (gh) installed.
  command -v gh && (
    gh ext install meiji163/gh-notify
  )
}
uninstallOtherPackages() {
  command -v gh && (
    gh ext remove meiji163/gh-notify
  )
}

Install3rdDeps() {
  installRustPackages
  installGolangPackages
  installPythonPackages
  installNodejsPackages
  installOtherPackages
}
Uninstall3rdDeps() {
  uninstallOtherPackages
  uninstallNodejsPackages
  uninstallPythonPackages
  uninstallGolangPackages
  uninstallRustPackages
}
Install3rdDepsLite() {
  installGolangPackages
}
Uninstall3rdDepsLite() {
  uninstallGolangPackages
}

# -----------------------------------------------------------------------------
installCustomVim() {
  [ -d "${HOME}/workspace}" ] || mkdir -p "${HOME}/workspace"
  # install latest vim
  git clone https://github.com/vim/vim.git "${HOME}/workspace/vim"
  cd "${HOME}/workspace/vim/src" || return
  ./configure --enable-python3interp
  make && make test && sudo make install
  cd - || return
}

installCustomNeovim() {
  git clone https://github.com/neovim/neovim.git "${HOME}/workspace/neovim"
  cd "${HOME}/workspace/neovim" || return
  make CMAKE_BUILD_TYPE=RelWithDebInfo
  sudo make install
  cd - || return
}

# install nodejs LTS via nvm
installCustomNodejs() {
  printf "install nodejs LTS via nvm \n"
  curl --dns-servers 8.8.8.8 -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash

  # require make, g++, python,
  nvm install --lts
  nvm use --lts
}

uninstallCustomNodejs() {
  nvm uninstall --lst
}

# -----------------------------------------------------------------------------
# export functions
# -- Install3rdDeps
# -- Uninstall3rdDeps
# -- Install3rdDepsLite
# -- Uninstall3rdDepsLite
