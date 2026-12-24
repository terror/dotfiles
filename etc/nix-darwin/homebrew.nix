{
  homebrew = {
    enable = true;

    onActivation.cleanup = "check";

    taps = [
      "anomalyco/tap"

      {
        name = "terror/tap";
        trusted = true;
      }
    ];

    brews = [
      # Run your GitHub Actions locally
      "act"

      # Static checker for GitHub Actions workflow files
      "actionlint"

      # Java build tool
      "ant"

      # Record and share terminal sessions
      "asciinema"

      # Code searching, linting, rewriting
      "ast-grep"

      # Tool for generating GNU Standards-compliant Makefiles
      "automake"

      # AWS Cloud Development Kit - framework for defining AWS infra as code
      "aws-cdk"

      # Official Amazon AWS command-line interface
      "awscli"

      # Bourne-Again SHell, a UNIX command interpreter
      "bash"

      # Clone of cat(1) with syntax highlighting and Git integration
      "bat"

      # Decentralized, peer to peer payment network
      "bitcoin"

      # Formatting tools for C, C++, Obj-C, Java, JavaScript, TypeScript
      "clang-format"

      # Dynamic, general-purpose programming language
      "clojure"

      # Cross-platform make
      "cmake"

      "cocoapods"

      # GNU File, Shell, and Text utilities
      "coreutils"

      # Cross-platform C and C++ unit testing framework for the 21st century
      "criterion"

      # Diff that understands syntax
      "difftastic"

      # Load/unload environment variables based on $PWD
      "direnv"

      # C implementation of Markdown
      "discount"

      # More intuitive version of du in rust
      "dust"

      # Functional metaprogramming aware language built on Erlang VM
      "elixir"

      # GNU Emacs text editor
      "emacs"

      # LLVM bytecode to JavaScript compiler
      "emscripten"

      # Calculator REPL, similar to bc(1)
      "eva"

      # Like neofetch, but much faster because written mostly in C
      "fastfetch"

      # Simple, fast and user-friendly alternative to find
      "fd"

      # Play, record, convert, and stream select audio and video codecs
      "ffmpeg"

      # Banner-like program prints strings as ASCII art
      "figlet"

      # Serialization library for C++, supporting Java, C#, and Go
      "flatbuffers"

      # Command-line tools for fly.io services
      "flyctl"

      # Command-line fuzzy finder written in Go
      "fzf"

      # GNU awk utility
      "gawk"

      # GNU compiler collection
      "gcc"

      # WebDriver <-> Marionette proxy
      "geckodriver"

      # GitHub command-line tool
      "gh"

      # Distributed revision control system
      "git"

      # Highly customizable changelog generator
      "git-cliff"

      # Enable transparent encryption/decryption of files in a git repo
      "git-crypt"

      # Syntax-highlighting pager for git and diff output
      "git-delta"

      # Git extension for versioning large files
      "git-lfs"

      # Statically typed language for the Erlang VM
      "gleam"

      # GNU Privacy Guard (OpenPGP)
      "gnupg"

      # Command-driven, interactive function plotting
      "gnuplot"

      # Open source programming language to build simple/reliable/efficient software
      "go"

      # Fast linters runner for Go
      "golangci-lint"

      # Golang formatter that fixes long lines
      "golines"

      # Reformats Java source code to comply with Google Java Style
      "google-java-format"

      # Deliver Go binaries as fast and easily as possible
      "goreleaser"

      # Open-source build automation tool based on the Groovy and Kotlin DSL
      "gradle"

      # Graph visualization software from AT&T and Bell Labs
      "graphviz"

      # GNU Ubiquitous Intelligent Language for Extensions
      "guile"

      # Tool for glamorous shell scripts
      "gum"

      # CLI for Heroku
      "heroku"

      # Git hook and pre-commit lint manager
      "hk"

      # Improved top (interactive process viewer)
      "htop"

      # User-friendly cURL replacement (command-line HTTP client)
      "httpie"

      # Configurable static site generator
      "hugo"

      # Command-line benchmarking tool
      "hyperfine"

      # Tools and libraries to manipulate images in select formats
      "imagemagick"

      # Dynamic language and bytecode vm
      "janet"

      # Git-compatible distributed version control system
      "jj"

      # Lightweight and flexible command-line JSON processor
      "jq"

      # Handy way to save and run project-specific commands
      "just"

      # Add indentation to LaTeX files
      "latexindent"

      # Graphical front-end for GCC's coverage testing tool (gcov)
      "lcov"

      # Linux virtual machines
      "lima"

      # CLI for the Linode API
      "linode-cli"

      # Next-gen compiler infrastructure
      "llvm@18"

      # Powerful, lightweight programming language
      "lua"

      # Mac App Store command-line interface
      "mas"

      # Java-based project management
      "maven"

      # Fast and user friendly build system
      "meson"

      # Scala language server
      "metals"

      # Polyglot runtime manager (asdf rust clone)
      "mise"

      # Minimal CLI coding agent
      "mistral-vibe"

      # MIT/GNU Scheme development tools and runtime library
      "mit-scheme"

      # Open source relational database management system
      "mysql"

      # Netwide Assembler (NASM) is an 80x86 assembler
      "nasm"

      # Ambitious Vim-fork focused on extensibility and agility
      "neovim"

      # HTTP(S) server and reverse proxy, and IMAP/POP3 proxy server
      "nginx"

      # Small build system for use with gyp or CMake
      "ninja"

      # RSS reader for the terminal
      "nom"

      # Command-line Git information tool
      "onefetch"

      # OCaml package manager
      "opam"

      # Development kit for the Java programming language
      "openjdk"

      # Swiss-army knife of markup format conversion
      "pandoc"

      # Port of pdftk in java
      "pdftk-java"

      # CLI for the Pkl programming language
      "pkl"

      # Fast, disk space efficient package manager
      "pnpm"

      # PDF rendering library (based on the xpdf-3.0 code base)
      "poppler"

      # Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML
      "prettier"

      # Linter for prose
      "proselint"

      # Show ps output as a tree
      "pstree"

      # Generic machine emulator and virtualizer
      "qemu"

      # Cross-platform application and UI framework
      "qt"

      # Software environment for statistical computing
      {
        name = "r";
        link = false;
      }

      # Develop and deploy code with zero configuration
      "railway"

      # Persistent key-value database, with built-in net interface
      "redis"

      # Search tool like grep and The Silver Searcher
      "ripgrep"

      # Readline wrapper: adds readline support to tools that lack it
      "rlwrap"

      # Utility that provides fast incremental file transfer
      "rsync"

      # Powerful, clean, object-oriented scripting language
      "ruby"

      # Extremely fast Python linter, written in Rust
      "ruff"

      # Build tool for Scala projects
      "sbt"

      # JVM-based programming language
      "scala"

      # Rich git commit graph in your terminal
      "serie"

      # Static analysis and lint tool, for (ba)sh scripts
      "shellcheck"

      # Autoformat shell script source code
      "shfmt"

      # Tool to create intelligent and beautiful documentation
      "sphinx-doc"

      # Command-line utility for SQLx, the Rust SQL toolkit
      "sqlx-cli"

      # Cross-shell prompt for astronauts
      "starship"

      # Opinionated Lua code formatter
      "stylua"

      # Easiest, most secure way to use WireGuard and 2FA
      "tailscale"

      # User interface to the TELNET protocol
      "telnet"

      # OCR (Optical Character Recognition) engine
      "tesseract"

      # Terminal multiplexer
      "tmux"

      # Program that allows you to count code, quickly
      "tokei"

      # Upgrade all the things
      "topgrade"

      # Display directories as trees (with optional color/HTML output)
      "tree"

      # Parser generator tool
      "tree-sitter-cli"

      # Extremely fast Python type checker, written in Rust
      "ty"

      # Markup-based typesetting system
      "typst"

      # Beautiful and reliable typst code formatter
      "typstyle"

      # Validating, recursive, caching DNS resolver
      "unbound"

      # Maintained ctags implementation
      "universal-ctags"

      # Extremely fast Python package installer and resolver, written in Rust
      "uv"

      # Google's JavaScript engine
      "v8"

      # Standalone JIT-style runtime for WebAssembly, using Cranelift
      "wasmtime"

      # Executes a program periodically, showing output fullscreen
      "watch"

      # Watch files and take action when they change
      "watchman"

      # Internet file retriever
      "wget"

      # Show the current WiFi network password
      "wifi-password"

      # Allow GNU Readline to be used with arbitrary programs
      "with-readline"

      # JavaScript package manager
      "yarn"

      # Find security issues in GitHub Actions setups
      "zizmor"

      # Shell extension to navigate your filesystem faster
      "zoxide"

      # Bulk rename files using your favorite editor
      "terror/tap/edmv"

      # Back up and search your shell history with SQLite
      "terror/tap/honu"

      # JavaScript engine written in Blood
      "terror/tap/ichor"

      # Language server for just
      "terror/tap/just-lsp"

      # Coding agent focused on performance and simplicity
      "terror/tap/kotomori"

      # Session picker for opencode
      "terror/tap/ocs"

      # Interpolate shell command output directly into markdown
      "terror/tap/present"

      # Terminal audio spectrum visualizer
      "terror/tap/pulse"

      # Linter and language server for pyproject.toml files
      "terror/tap/pyproject"

      # Project scaffolding utility
      "terror/tap/skeleton"

      # Centralized view for all of your tmux panes
      "terror/tap/spymux"

      # Tool to manage your dotfiles
      "terror/tap/strew"

      # Configurable project cleaning tool
      "terror/tap/swab"

      # Arbitrary precision calculator language
      "terror/tap/val"

      # Profile plugin startup times for Vim and Neovim
      "terror/tap/vim-profiler"

      # Simple git worktree manager
      "terror/tap/wt"
    ];

    casks = [
      # Command-line interface for 1Password
      "1password-cli"

      # Password manager
      "1password@nightly"

      # GPU-accelerated terminal emulator
      "alacritty"

      # Terminal interface for Antigravity agents
      "antigravity-cli"

      # Microsoft Azure CLI 2.0
      "azure-cli"

      # Virtual Audio Driver
      "blackhole-2ch"

      # Virtual Audio Driver
      "blackhole-64ch"

      # OpenAI's official ChatGPT desktop app
      "chatgpt"

      # Anthropic's official Claude AI desktop app
      "claude"

      # OpenAI's coding agent that runs in your terminal
      "codex"

      # Command-line agent for Cursor
      "cursor-cli"

      # Plugin-based AI agent desktop application
      "deepseek-harness"

      # Voice and text chat software
      "discord"

      # Client for the Dropbox cloud storage service
      "dropbox"

      # Web browser
      "firefox"

      "font-caskaydia-cove-nerd-font"

      "font-fira-code"

      "font-fontawesome"

      "font-inter"

      # Terminal emulator that uses platform-native UI and GPU acceleration
      "ghostty"

      # Web browser
      "google-chrome"

      # Open-source keystroke visualiser
      "keycastr"

      # Reverse proxy, secure introspectable tunnels to localhost
      "ngrok"

      # Open-source software for live streaming and screen recording
      "obs"

      # Get up and running with large language models locally
      "ollama-app"

      # Android file transfer
      "openmtp"

      # Replacement for Docker Desktop
      "orbstack"

      # Move and resize windows using keyboard shortcuts or snap areas
      "rectangle"

      # Block your own access to distracting websites
      "selfcontrol"

      # Tool for sending personal documents to Kindles from Macs
      "send-to-kindle"

      # Team communication and collaboration software
      "slack"

      # Music streaming service
      "spotify"

      # Minimal GUI for AI code agents
      "t3-code"

      # Application launcher and productivity tool
      "tinycast"

      # Development environment
      "vagrant"

      # Multiplayer code editor
      "zed"

      # Gecko based web browser
      "zen"

      # Local voice dictation
      "anomalyco/tap/hex"

      # Durable agent orchestrator
      "terror/tap/lab"

      # Native control plane for coding agents
      "terror/tap/mikage"

      # Native note taking application
      "terror/tap/nagi"
    ];

    masApps = {
      Kindle = 302584613;
      "Okta Verify" = 490179405;
      Things = 904280696;
      Xcode = 497799835;
    };
  };
}
