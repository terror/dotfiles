{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.nil
    pkgs.nixfmt
  ];

  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";

  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };

  system.defaults.NSGlobalDomain = {
    ApplePressAndHoldEnabled = false;
    InitialKeyRepeat = 15;
    KeyRepeat = 2;
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticDashSubstitutionEnabled = false;
    NSAutomaticPeriodSubstitutionEnabled = false;
    NSAutomaticQuoteSubstitutionEnabled = false;
    NSAutomaticSpellingCorrectionEnabled = false;
  };

  system.defaults.dock = {
    autohide = true;
    mru-spaces = false;
    persistent-apps = [
      "/Applications/1Password.app"
      "/Applications/Alacritty.app"
      "/System/Applications/Calendar.app"
      "/Applications/Discord.app"
      "/Applications/OrbStack.app"
      "/Applications/Spotify.app"
      "/Applications/T3 Code (Beta).app"
      "/Applications/Tailscale.app"
      "/Applications/Things3.app"
      "/Applications/Zen.app"
    ];
    show-recents = false;
    tilesize = 120;
  };

  system.defaults.finder = {
    AppleShowAllExtensions = true;
    FXEnableExtensionChangeWarning = false;
    FXPreferredViewStyle = "Nlsv";
    ShowPathbar = true;
    _FXShowPosixPathInTitle = true;
    _FXSortFoldersFirst = true;
  };

  system.primaryUser = "liam";

  system.startup.chime = false;

  system.stateVersion = 6;
}
