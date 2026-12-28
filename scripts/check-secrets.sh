#!/usr/bin/env bash
# Fail if the repository contains likely private network data or credentials.
#
#   check-secrets.sh                  scan the tracked files
#   check-secrets.sh --staged         scan what is about to be committed
#   check-secrets.sh --commits ARGS   scan every commit of `git rev-list ARGS`
#
# Besides generic patterns it looks for your own private strings: the camera
# passwords and hosts in your CamView configuration, plus each line of the
# untracked file `.secret-patterns` (camera names, usernames, e-mail...).
#
# Never write a real secret in this script: the repository is public. Matches
# are reported as file and line only, so they never reach a terminal or a log.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

pattern='(192\.168\.|10\.[0-9]+\.[0-9]+\.[0-9]+|172\.(1[6-9]|2[0-9]|3[01])\.|password[[:space:]]*=[[:space:]]*"[^"]+")'
exclude=(':!Cargo.lock' ':!docs/example-config.toml')

strings=""
if [[ -f .secret-patterns ]]; then
    strings+=$(cat .secret-patterns)$'\n'
fi
config="$HOME/.config/camview/config.toml"
if [[ -f $config ]]; then
    strings+=$(
        python3 -I - "$config" <<'PY'
import sys, tomllib

with open(sys.argv[1], "rb") as file:
    for camera in tomllib.load(file).get("cameras", []):
        password = str(camera.get("password", ""))
        # Also without its trailing symbols, which is easy to guess back.
        trimmed = password.rstrip("!@#$%^&*?.,;:-_+=~")
        for value in (password, trimmed, str(camera.get("host", ""))):
            if len(value) >= 5:
                print(value)
PY
    )
fi
# An empty pattern would match every line.
strings=$(grep '[^[:space:]]' <<<"$strings" || true)

found=0

# scan LABEL GIT-GREP-FLAGS [COMMIT]
scan() {
    local label=$1 flags=$2 rev=${3:-} fields=2 hits
    [[ -n $rev ]] && fields=3
    # shellcheck disable=SC2086 # $flags and $rev are meant to be split or empty
    if hits=$(git grep $flags -nEI -e "$pattern" $rev -- . "${exclude[@]}"); then
        echo "${label}private address or password in:"
        cut -d: -f1-"$fields" <<<"$hits"
        found=1
    fi
    # shellcheck disable=SC2086
    if [[ -n $strings ]] && hits=$(git grep $flags -lIiF -f <(printf '%s\n' "$strings") $rev -- .); then
        echo "${label}one of your private strings in:"
        echo "$hits"
        found=1
    fi
}

case ${1:-} in
    "") scan "" "" ;;
    --staged) scan "" --cached ;;
    --commits)
        shift
        commits=$(git rev-list "$@")
        for commit in $commits; do
            scan "commit ${commit:0:7}: " "" "$commit"
            message=$(git log -1 --format=%B "$commit")
            if grep -qE "$pattern" <<<"$message" ||
                { [[ -n $strings ]] && grep -qiF -f <(printf '%s\n' "$strings") <<<"$message"; }; then
                echo "commit ${commit:0:7}: private data in its message."
                found=1
            fi
        done
        ;;
    *)
        echo "usage: $0 [--staged | --commits REV-LIST-ARGS]" >&2
        exit 2
        ;;
esac

if ((found)); then
    echo
    echo "Potential private data or credentials found. Remove them before committing." >&2
    exit 1
fi

echo "Secret scan: no obvious private data or credentials found."
