alias c := check

default:
  just --list

install: brew mise

[group: 'dev']
brew-dump:
  cd etc/brew && brew dump

[group: 'dev']
check:
  grep -ls '^#!.*bash' bin/* | xargs shellcheck bootstrap
  stylua --check .

[group: 'install']
bootstrap:
  ./bootstrap

[group: 'install']
brew:
  brew bundle install --file=etc/brew/Brewfile

[group: 'install']
darwin host=`scutil --get LocalHostName`: nix
  #!/usr/bin/env bash
  set -euo pipefail
  if command -v darwin-rebuild > /dev/null; then
    sudo darwin-rebuild switch --flake ./etc/nix-darwin#{{host}}
  else
    sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ./etc/nix-darwin#{{host}}
  fi

[group: 'install']
codex-plugin:
  cp etc/mcp.json etc/codex/plugin/mcp.json
  codex plugin add dotfiles@dotfiles

[group: 'install']
mise: brew
  mise install

[group: 'install']
nix:
  command -v nix > /dev/null || curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install