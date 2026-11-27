# Nix-darwin management tasks

# Show available tasks
list:
    @{{quote(just_executable())}} --justfile {{quote(justfile())}} --list

# Install and activate nix-darwin for the first time
init:
    @./scripts/init.sh

# Apply the nix-darwin configuration
switch:
    @./scripts/switch.sh

# Clean up old generations and run garbage collection
clean:
    @./scripts/clean.sh

# Update flake inputs and apply the configuration
upgrade:
    @./scripts/upgrade.sh
