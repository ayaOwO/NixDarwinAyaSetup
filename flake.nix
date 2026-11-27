{
  description = "Aya's MacBook Air nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
    }:
    let
      configuration =
        { ... }:
        {
          environment.systemPackages = [ ];

          homebrew = {
            enable = true;
            prefix = "/opt/homebrew";
            enableZshIntegration = true;

            taps = [
              { name = "nikitabobko/tap"; trusted = true; }
              { name = "FelixKratz/formulae"; trusted = true; }
              { name = "theboredteam/boring-notch"; trusted = true; }
            ];

            brews = [
              "angular-cli"
              "gh"
              "just"
              "neovim"
              "nixfmt"
              "node"
              "python"
              "mas"
              "uv"
              "wireguard-tools"
            ];

            casks = [
              "nikitabobko/tap/aerospace"
              "postman"
              "google-chrome"
              "jordanbaird-ice@beta"
              "dotnet-sdk"
              "zoom"
              "spotify"
              "spotmenu"
              "pgadmin4"
              "font-maple-mono-nf"
              "sf-symbols"
              "ngrok"
              "obs"
              "claude"
              "chatgpt"
              "obsidian"
              "rider"
              "pycharm"
              "theboredteam/boring-notch/boring-notch"
            ];

            masApps = {
              "Word" = 462054704;
              "Excel" = 462058435;
              "WhatsApp" = 310633997;
            };

            onActivation = {
              autoUpdate = true;
              upgrade = true;
              cleanup = "uninstall";
            };
          };

          system.primaryUser = "ayak";

          launchd.user.agents.wallpaper.serviceConfig = {
            ProgramArguments = [
              "/usr/bin/osascript"
              "-l"
              "JavaScript"
              "${./scripts/set-wallpaper.js}"
              "${./wallpaper.jpg}"
            ];
            LimitLoadToSessionType = "Aqua";
            RunAtLoad = true;
          };

          system.defaults = {
            finder = {
              ShowPathbar = true;
              ShowStatusBar = true;
              FXPreferredViewStyle = "clmv"; # List view
            };

            menuExtraClock = {
              ShowDate = 0; # 0 = When space allows 1 = Always 2 = Never.
              Show24Hour = true;
              ShowSeconds = false;
              ShowDayOfWeek = true;
            };
            dock = {
              wvous-tl-corner = 1; # Top-left: Mission Control
              wvous-tr-corner = 12; # Top-right: Notification Center
              wvous-br-corner = 1; # Bottom-right: disabled
              wvous-bl-corner = 1; # Bottom-left: disabled

              autohide = true;
              persistent-apps = [
                "System/Applications/Apps.app"
                "/System/Cryptexes/App/System/Applications/Safari.app"
                "/System/Applications/Mail.app"
                "/System/Applications/Calendar.app"
                "/Applications/Obsidian.app"
                "/Applications/Rider.app"
                "/Applications/PyCharm.app"
                "/Applications/Spotify.app"
                "/System/Applications/Utilities/Terminal.app"
              ];
            };
            NSGlobalDomain = {
              AppleShowAllExtensions = true;
              AppleShowAllFiles = true;
              AppleICUForce24HourTime = true;
              _HIHideMenuBar = true;
              InitialKeyRepeat = 15;
              KeyRepeat = 2;
              ApplePressAndHoldEnabled = false;
            };
            screencapture.location = "~/Pictures/Screenshots";
            spaces.spans-displays = false; # Must be false for tiling window managers to work properly

          };

          nix.enable = false;
          nix.settings.experimental-features = "nix-command flakes";
          nixpkgs.config.allowUnfree = true;
          security.pam.services.sudo_local.touchIdAuth = true;

          system.configurationRevision = self.rev or self.dirtyRev or null;
          system.stateVersion = 6;
          nixpkgs.hostPlatform = "aarch64-darwin";
        };
    in
    {
      darwinConfigurations."Ayas-MacBook-Air" = nix-darwin.lib.darwinSystem {
        modules = [ configuration ];
      };
    };
}
