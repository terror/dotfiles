{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.nil
    pkgs.nixfmt
  ];

  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";

  power.sleep.display = 60;

  programs.zsh = {
    enableBashCompletion = false;
    enableCompletion = false;
    promptInit = "";
  };

  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };

  system.defaults.CustomUserPreferences."com.abueammar.tinycast".settingsFileEnabled = true;

  system.defaults.NSGlobalDomain = {
    AppleInterfaceStyle = "Dark";
    AppleKeyboardUIMode = 2;
    ApplePressAndHoldEnabled = false;
    InitialKeyRepeat = 15;
    KeyRepeat = 2;
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticDashSubstitutionEnabled = false;
    NSAutomaticInlinePredictionEnabled = false;
    NSAutomaticPeriodSubstitutionEnabled = false;
    NSAutomaticQuoteSubstitutionEnabled = false;
    NSAutomaticSpellingCorrectionEnabled = false;
  };

  system.defaults.WindowManager.EnableTiledWindowMargins = false;

  system.defaults.controlcenter.BatteryShowPercentage = true;

  system.defaults.desktopservices = {
    DSDontWriteNetworkStores = true;
    DSDontWriteUSBStores = true;
  };

  system.defaults.dock = {
    autohide = true;
    mru-spaces = false;
    show-recents = false;
    tilesize = 120;
    wvous-br-corner = 1;
  };

  system.defaults.finder = {
    AppleShowAllExtensions = true;
    FXDefaultSearchScope = "SCcf";
    FXEnableExtensionChangeWarning = false;
    FXPreferredViewStyle = "Nlsv";
    ShowPathbar = true;
    ShowStatusBar = true;
    _FXSortFoldersFirst = true;
  };

  system.defaults.screencapture.location = "~/Library/CloudStorage/Dropbox/media";

  system.defaults.trackpad.Clicking = true;

  system.primaryUser = "liam";

  system.startup.chime = false;

  system.stateVersion = 6;
}
