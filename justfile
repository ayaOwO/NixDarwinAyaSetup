# Nix-darwin management tasks

# Show available tasks
list:
    @{{quote(just_executable())}} --justfile {{quote(justfile())}} --list

# Apply the nix-darwin configuration
switch:
    @bash scripts/switch/switch.sh

# Clean up old generations and run garbage collection
clean:
    @bash scripts/clean/clean.sh

# Update flake inputs and apply the configuration
upgrade:
    @bash scripts/upgrade/upgrade.sh
