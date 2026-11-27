# NixDarwinAyaSetup

nix-darwin configuration for an Apple Silicon Mac. nix-darwin manages the Homebrew package list in `flake.nix`.

## Setup

1. From the repository directory, run `./scripts/install/install.sh` to install recommended macOS updates. Restart if prompted.
2. Install Nix by following the [Lix installation instructions](https://lix.systems/install/).
3. Make sure Homebrew is installed at `/opt/homebrew`.
4. Run `./scripts/switch/switch.sh` from the repository directory to apply the nix-darwin configuration and install the configured Homebrew packages.
