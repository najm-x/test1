#!/usr/bin/env bash
set -eu
umask 077

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <HTTPS_URL> [args...]" >&2
  exit 1
fi

url="$1"
shift

dir="/tmp/dot-script-$UID"
file="$dir/script.sh"
mkdir -p -- "$dir"
[[ ! -L $dir && -O $dir && $(stat -c %a -- "$dir") == 700 ]] || exit 1

trap 'rm -f -- "$file.part"' EXIT

curl -q -fsSL --proto '=https' --proto-redir '=https' -o "$file.part" -- "$url"
mv -- "$file.part" "$file"
env -u BASH_ENV bash "$file" "$@"
