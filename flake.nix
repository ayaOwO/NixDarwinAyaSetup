{
  description = "Aya's MacBook Air nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    glazewm-config = {
      url = "github:ayaOwO/glazeWM3-config/main";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      glazewm-config,
      home-manager,
      nix-darwin,
      nixpkgs,
    }:
    let
      configuration =
        { config, ... }:
        {
          environment.systemPackages = [ ];

          homebrew = {
            enable = true;
            prefix = "/opt/homebrew";
            enableZshIntegration = true;

            taps = [
              { name = "glzr-io/tap"; trusted = true; }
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
              "codex"
              "glzr-io/tap/glazewm"
              "glzr-io/tap/zebar"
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
              "docker-desktop"
            ];

            masApps = {
              "Word" = 462054704;
              "Excel" = 462058435;
              "WhatsApp" = 310633997;
              "Bitwarden" = 1352778147;
              "uBlock Origin Lite" = 6745342698;
            };

            onActivation = {
              autoUpdate = true;
              upgrade = true;
              cleanup = "uninstall";
            };
          };

          system.primaryUser = "ayak";
          users.users.ayak.home = "/Users/ayak";

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "before-home-manager";
            users.ayak = {
              home.stateVersion = "26.05";
              # Adapt the Windows commands from the shared config for macOS.
              home.file.".glzr/glazewm/config.yaml".text = builtins.replaceStrings
                [
                  "shell-exec --hide-window zebar"
                  "shell-exec --hide-window  taskkill /IM zebar.exe /F"
                  "'shell-exec cmd'"
                ]
                [
                  "shell-exec /usr/bin/open -a /Applications/Zebar.app"
                  "shell-exec /usr/bin/pkill -x zebar"
                  "'shell-exec /usr/bin/open -a Terminal'"
                ]
                (builtins.readFile "${glazewm-config}/glazewm/config.yaml");
            };
          };

          launchd.user.agents.ensure-repos.serviceConfig = {
            ProgramArguments = [
              "/bin/mkdir"
              "-p"
              "${config.users.users.${config.system.primaryUser}.home}/Repos"
            ];
            LimitLoadToSessionType = "Aqua";
            RunAtLoad = true;
          };

          launchd.user.agents.wallpaper.serviceConfig = {
            ProgramArguments = [
              "/usr/bin/osascript"
              "-l"
              "JavaScript"
              "${./scripts/set-wallpaper/set-wallpaper.js}"
              "${./scripts/set-wallpaper/wallpaper.jpg}"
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
              wvous-tl-corner = 1; # Top-left: Disabled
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
            CustomUserPreferences.NSGlobalDomain.AppleAccentColor = 3; # Green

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
          nixpkgs.config.allowUnfree = true;
          security.pam.services.sudo_local.touchIdAuth = true;

          system.configurationRevision = self.rev or self.dirtyRev or null;
          system.stateVersion = 7;
          nixpkgs.hostPlatform = "aarch64-darwin";
        };
    in
    {
      darwinConfigurations."Ayas-MacBook-Air" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          home-manager.darwinModules.home-manager
        ];
      };
    };
}
