alias c := check

default:
  just --list

[group: 'install']
bootstrap:
  ./bootstrap

[group: 'dev']
check:
  hk check --all

[group: 'maintenance']
clean:
  bin/clean

[group: 'install']
darwin host=`scutil --get LocalHostName`: nix
  #!/usr/bin/env bash
  set -euo pipefail

  if command -v darwin-rebuild > /dev/null; then
    rebuild=(darwin-rebuild)
  else
    rebuild=(nix run nix-darwin/master#darwin-rebuild --)
  fi

  sudo "${rebuild[@]}" switch --flake "./etc/nix-darwin#{{host}}"

[group: 'install']
hex:
  hex settings apply etc/hex.json

[group: 'install']
hooks: mise
  mise exec -- hk install

[group: 'install']
install host=`scutil --get LocalHostName`: (darwin host) mise hex hooks mcp plugins

[group: 'install']
mcp:
  bin/mcp-sync

[group: 'install']
mise:
  mise trust
  mise install

[group: 'install']
nix:
  #!/usr/bin/env bash
  set -euo pipefail

  if ! command -v nix > /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix \
      | sh -s -- install
  fi

[group: 'install']
plugins:
  ~/.tmux/plugins/tpm/bin/install_plugins
  nvim --headless '+Lazy! restore' +qa
