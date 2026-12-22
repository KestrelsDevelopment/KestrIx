#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

system=$(nix eval --raw --impure --expr builtins.currentSystem)
names=$(nix eval --raw ".#packages.$system" \
    --apply 'p: builtins.concatStringsSep "\n" (builtins.attrNames p)')

installables=()
for name in $names; do
    installables+=(".#packages.$system.$name")
done

nix build --no-link --keep-going --print-out-paths "$@" "${installables[@]}"