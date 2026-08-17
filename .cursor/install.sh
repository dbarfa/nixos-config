#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the nixos-config flake.
# Installs single-user Nix (no systemd/daemon required), enables flakes,
# exposes Nix to non-login agent shells, and warms + validates the flake.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NIX_PROFILE_SCRIPT="$HOME/.nix-profile/etc/profile.d/nix.sh"

# 1. Install Nix in single-user mode if it is not already present.
#    Cloud Agent VMs run without systemd (PID 1 is tini), so the daemon-based
#    multi-user install is not appropriate; single-user keeps everything under
#    /nix owned by the current user.
if [ ! -e "$NIX_PROFILE_SCRIPT" ]; then
  echo "Installing Nix (single-user)..."
  curl -fsSL https://nixos.org/nix/install -o /tmp/nix-install.sh
  sh /tmp/nix-install.sh --no-daemon
fi

# 2. Enable flake features globally for this user.
mkdir -p "$HOME/.config/nix"
if ! grep -qs 'experimental-features' "$HOME/.config/nix/nix.conf" 2>/dev/null; then
  echo 'experimental-features = nix-command flakes' >> "$HOME/.config/nix/nix.conf"
fi

# 3. Make `nix` available in non-login agent shells (install only edits
#    ~/.profile, which non-login bash shells do not read).
if ! grep -qs 'nix-profile/etc/profile.d/nix.sh' "$HOME/.bashrc" 2>/dev/null; then
  echo ". \"$NIX_PROFILE_SCRIPT\"" >> "$HOME/.bashrc"
fi

# 4. Load Nix into the current shell.
# shellcheck disable=SC1090
. "$NIX_PROFILE_SCRIPT"

# 5. Warm the flake inputs and validate that every configuration evaluates.
#    --accept-flake-config trusts the flake's nixConfig (community cache).
cd "$REPO_ROOT"
nix flake check --no-build --accept-flake-config

# 6. Realize the flake formatter so `nix fmt` works offline/instantly (its
#    binary output is baked into the environment build instead of fetched
#    from cache.nixos.org on first use).
nix build --no-link --accept-flake-config ".#formatter.$(nix eval --raw --impure --expr builtins.currentSystem)"

echo "Nix environment ready: $(nix --version)"
