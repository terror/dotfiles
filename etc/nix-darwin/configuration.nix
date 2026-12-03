{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.nil
    pkgs.nixfmt
  ];

  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";

  programs.zsh = {
    enableBashCompletion = false;
    enableCompletion = false;
    promptInit = "";
  };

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
    show-recents = false;
    tilesize = 120;
  };

  system.defaults.finder = {
    AppleShowAllExtensions = true;
    FXEnableExtensionChangeWarning = false;
    FXPreferredViewStyle = "Nlsv";
    ShowPathbar = true;
    _FXSortFoldersFirst = true;
  };

  system.primaryUser = "liam";

  system.startup.chime = false;

  system.stateVersion = 6;
}
