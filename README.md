# NixDarwinAyaSetup

nix-darwin configuration for an Apple Silicon Mac. nix-darwin manages the Homebrew package list in `flake.nix`.

## Setup

1. From the repository directory, run `./scripts/install.sh` to install recommended macOS updates. Restart if prompted.
2. Install Nix by following the [Lix installation instructions](https://lix.systems/install/).
3. Make sure Homebrew is installed at `/opt/homebrew`.
4. Run `./scripts/init.sh` from the repository directory to install nix-darwin and apply the configuration.

For routine changes, run `just switch` from the repository or `./switch.sh` from `scripts/`.

## SketchyBar

The bar configuration and its scripts are in `scripts/sketchybar/`. The Now Playing item uses
`media-control` to show the title and artist from the player currently reporting playback to macOS.

Open **SketchyBar Calendar** once and allow Calendar access. The bar counts down to the end of the
current timed event or the start of the next one in the coming week. To limit it to specific calendars, list their names in
`~/.config/sketchybar/calendars.txt`, one per line.

- [ ] Research optional lyrics for the Now Playing item.
