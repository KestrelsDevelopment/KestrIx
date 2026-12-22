#! /usr/bin/env bash

nix eval .#packages --json | jq