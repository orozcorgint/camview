#!/usr/bin/env bash
# Fail if tracked files contain likely private network data or credentials.
#
# Never write a real secret in this script: the repository is public. To also
# check for your own private strings (camera names, hosts, passwords), list
# them one per line in the untracked file `.secret-patterns`.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

found=0

pattern='(192\.168\.|10\.[0-9]+\.[0-9]+\.[0-9]+|172\.(1[6-9]|2[0-9]|3[01])\.|password[[:space:]]*=[[:space:]]*"[^"]+")'
if git grep -nEI "$pattern" -- \
    ':!Cargo.lock' \
    ':!docs/example-config.toml'; then
    found=1
fi

# Only file names are printed for private strings, so that the strings
# themselves never reach a terminal or a log.
private=.secret-patterns
if [[ -f $private ]] && grep -q '[^[:space:]]' "$private"; then
    if git grep -lIF -f <(grep '[^[:space:]]' "$private") -- .; then
        echo "The files above contain a string listed in $private." >&2
        found=1
    fi
fi

if ((found)); then
    echo
    echo "Potential private data or credentials found. Remove them before committing." >&2
    exit 1
fi

echo "Secret scan: no obvious private data or credentials found."
