alias c := check

default:
  just --list

install host=`scutil --get LocalHostName`: (darwin host) mise hooks mcp plugins

[group: 'dev']
check:
  hk check --all

[group: 'maintenance']
clean:
  bin/clean

[group: 'install']
bootstrap:
  ./bootstrap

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
hooks: mise
  mise exec -- hk install

[group: 'install']
mcp:
  bin/mcp-sync

[group: 'install']
mise:
  mise trust
  mise install

[group: 'install']
plugins:
  ~/.tmux/plugins/tpm/bin/install_plugins
  nvim --headless '+Lazy! restore' +qa

[group: 'install']
nix:
  #!/usr/bin/env bash
  set -euo pipefail

  if ! command -v nix > /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix \
      | sh -s -- install
  fi