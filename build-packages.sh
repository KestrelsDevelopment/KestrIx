#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

nix-build --no-out-link --keep-going "$@" -E '
    let
        pkgs = import <nixpkgs> { };
        overlay = (import ./overlays/overlays.nix).default;
    in
    builtins.attrValues (overlay pkgs pkgs)
'