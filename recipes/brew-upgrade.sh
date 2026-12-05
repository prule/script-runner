#!/usr/bin/env bash
# Updates Homebrew, upgrades installed packages and removes old versions.
set -euo pipefail
brew update
outdated=$(brew outdated --quiet | wc -l | tr -d ' ')
brew upgrade
brew cleanup
echo "Upgraded $outdated package(s)"
