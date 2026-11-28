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
  };

  outputs =
    inputs@{
      self,
      home-manager,
      nix-darwin,
      nixpkgs,
    }:
    let
      configuration =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          aerospace = "${config.homebrew.prefix}/bin/aerospace";
          workspaces = lib.escapeShellArgs (
            (builtins.fromTOML (builtins.readFile ./aerospace.toml)).persistent-workspaces
          );
          sketchybar = "${config.homebrew.prefix}/bin/sketchybar";
          calendarStatus = pkgs.stdenv.mkDerivation {
            pname = "sketchybar-calendar-status";
            version = "1.0";
            dontUnpack = true;
            nativeBuildInputs = [ pkgs.swift ];
            buildPhase = ''
              swiftc -O -target arm64-apple-macosx14.0 ${./scripts/sketchybar/calendar-status.swift} \
                -o sketchybar-calendar-status
            '';
            installPhase = ''
              app="$out/Applications/SketchyBar Calendar.app"
              install -Dm755 sketchybar-calendar-status "$app/Contents/MacOS/sketchybar-calendar-status"
              install -Dm644 ${./scripts/sketchybar/calendar-status.plist} "$app/Contents/Info.plist"
            '';
            postFixup = ''
              /usr/bin/codesign --force --sign - "$app"
            '';
          };
          scriptText =
            name: variables: arguments:
            lib.concatMapAttrsStringSep "\n" (key: value: "${key}=${lib.escapeShellArg value}") variables
            + arguments
            + builtins.readFile (./scripts/sketchybar + "/${name}.sh");
          workspaceArgs = "\nset -- ${workspaces}\n";
          scripts = {
            refreshBar = pkgs.writeShellScript "sketchybar-appearance" (
              scriptText "appearance" {
                AEROSPACE = aerospace;
                SKETCHYBAR = sketchybar;
              } workspaceArgs
            );
            refreshApps = pkgs.writeShellScript "sketchybar-workspace-apps" (
              scriptText "workspace-apps" {
                AEROSPACE = aerospace;
                SKETCHYBAR = sketchybar;
                JQ = lib.getExe pkgs.jq;
              } workspaceArgs
            );
            nowPlaying = pkgs.writeShellScript "sketchybar-now-playing" (
              scriptText "now-playing" {
                SKETCHYBAR = sketchybar;
                JQ = lib.getExe pkgs.jq;
                MEDIA_CONTROL = "${config.homebrew.prefix}/bin/media-control";
              } "\n"
            );
            calendarLabel = pkgs.writeShellScript "sketchybar-calendar-label" (
              scriptText "calendar-label" {
                SKETCHYBAR = sketchybar;
                CALENDAR_APP = "${calendarStatus}/Applications/SketchyBar Calendar.app";
              } "\n"
            );
          };
          sketchybarConfig = pkgs.writeShellScript "sketchybarrc" (
            scriptText "sketchybarrc" {
              AEROSPACE = aerospace;
              REFRESH_BAR = scripts.refreshBar;
              REFRESH_APPS = scripts.refreshApps;
              NOW_PLAYING = scripts.nowPlaying;
              CALENDAR_LABEL = scripts.calendarLabel;
            } workspaceArgs
          );
        in
        {
          environment.systemPackages = [ calendarStatus ];

          launchd.user.agents.sketchybar = {
            path = [
              "${config.homebrew.prefix}/bin"
              config.environment.systemPath
            ];
            serviceConfig = {
              ProgramArguments = [
                sketchybar
                "--config"
                (toString sketchybarConfig)
              ];
              KeepAlive = true;
              RunAtLoad = true;
            };
          };

          homebrew = {
            enable = true;
            prefix = "/opt/homebrew";
            enableZshIntegration = true;

            taps = [
              {
                name = "felixkratz/formulae";
                trusted = true;
              }
              {
                name = "nikitabobko/tap";
                trusted = true;
              }
            ];

            brews = [
              "felixkratz/formulae/sketchybar"
              "angular-cli"
              "gh"
              "just"
              "neovim"
              "nixfmt"
              "node"
              "python"
              "mas"
              "media-control"
              "uv"
              "wireguard-tools"
            ];

            casks = [
              "codex"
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
              home.file."justfile".source = ./home.justfile;
              home.file.".aerospace.toml".source = ./aerospace.toml;
            };
          };

          launchd.user.agents.ensure-directories.serviceConfig = {
            ProgramArguments = [
              "/bin/mkdir"
              "-p"
              "${config.users.users.${config.system.primaryUser}.home}/Repos"
              "${config.users.users.${config.system.primaryUser}.home}/Pictures/Screenshots"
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
              _HIHideMenuBar = false;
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
