#!/usr/bin/env bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
sudo -E nix run nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake .#Ayas-MacBook-Air
