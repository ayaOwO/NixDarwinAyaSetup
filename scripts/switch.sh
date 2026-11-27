#!/usr/bin/env bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
sudo darwin-rebuild switch --flake .#Ayas-MacBook-Air
