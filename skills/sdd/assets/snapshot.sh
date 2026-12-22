#!/usr/bin/env bash
# Capture the current code tree (tracked + nonignored untracked files).
# Does not modify HEAD, the real index, working files, or remote state.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/sdd-index.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
export GIT_INDEX_FILE="$scratch/index"
git read-tree HEAD
git add -A -- .
git write-tree
