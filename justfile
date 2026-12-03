alias c := check

default:
  just --list

install: brew mise hooks mcp

[group: 'dev']
brew-dump:
  cd etc/brew && brew dump

[group: 'dev']
check:
  hk check --all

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
hooks: mise
  mise exec -- hk install

[group: 'install']
mcp:
  bin/mcp-sync

[group: 'install']
mise: brew
  mise trust
  mise install

[group: 'install']
nix:
  command -v nix > /dev/null || curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install