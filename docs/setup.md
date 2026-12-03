## Setting up a new Mac

### 1. Install the Xcode command line tools

This provides `git`:

```sh
xcode-select --install
```

### 2. Clone the repository

Clone it to `~/dotfiles`, since some scripts (such as `opr`) expect it
there. Use HTTPS, because the
machine doesn't have an SSH key yet:

```sh
git clone https://github.com/terror/dotfiles ~/dotfiles
cd ~/dotfiles
```

### 3. Bootstrap

```sh
./bootstrap
```

This downloads `strew` and applies `strew.toml`, which:

- Links config files into `~`.
- Initializes git submodules (the zsh plugins and tpm).
- Installs Homebrew and `just`, then runs `just install`, which:
  - Installs the Brewfile.
  - Installs the mise tools in `etc/mise/config.toml`: Rust, Node, Python,
    and the cargo and npm packages.
  - Trusts the repository's `mise.toml` and installs the linters pinned in
    it.
  - Installs the `hk` pre-commit hook, which runs the checks in `hk.pkl`.
  - Loads the MCP servers in `etc/mcp.json` into Codex and OpenCode.

It then applies `box/NAME/strew.toml` if one exists for this machine's
hostname.

Expect `sudo` prompts from the Homebrew installer.

### 4. Name the machine and apply nix-darwin

Pick a short name for the machine, and add it to
`etc/nix-darwin/flake.nix`:

```nix
darwinConfigurations.NAME = host "NAME";
```

Then run:

```sh
just darwin NAME
```

This installs Nix if needed, sets the computer name and hostnames to `NAME`,
enables Touch ID for `sudo`, and applies the macOS defaults in
`etc/nix-darwin/configuration.nix`. After the first run, `just darwin`
picks up the name automatically.

### 5. Authenticate

```sh
ssh-keygen -t ed25519
gh auth login
gh ssh-key add ~/.ssh/id_ed25519.pub
git remote set-url origin git@github.com:terror/dotfiles.git
```

Sign in to the 1Password CLI (`op signin`), so that `opr` can resolve the
secrets in `etc/secrets.env`.

### 6. Finish up

- Open a new shell so it picks up `~/.zshrc`.
- Install the tmux plugins by pressing `C-a I` inside tmux.
- Launch `nvim` once, so lazy.nvim can install its plugins.

### MCP servers

`etc/mcp.json` lists the MCP servers for every agent. Claude Code and pi read
it directly. Codex and OpenCode get converted copies, so run `just mcp` after
editing it. `topgrade` also runs `just mcp`.

### Machine-specific config

To give a machine its own config, create `box/NAME/strew.toml`. Paths in it
are relative to that directory. For example, to add per-machine environment
variables and aliases:

```toml
[link]
"~/.extrarc" = "extrarc"
```

`~/.zshrc` sources `~/.extrarc` if it exists. Re-run `just bootstrap` to
apply the changes.

For per-machine nix-darwin settings, add a module to that machine's
`darwinConfigurations` entry in `etc/nix-darwin/flake.nix`.
