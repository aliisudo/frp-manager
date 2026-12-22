#!/usr/bin/env bash
# aliisudo | @ali_sudo_of | manager v1.0.0
set -euo pipefail
umask 077
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
[[ $EUID -eq 0 ]] || { echo "Run as root." >&2; exit 1; }
[[ -d /run/systemd/system ]] || { echo "A systemd host is required." >&2; exit 1; }
for dep in python3 sha256sum mktemp systemctl; do
    command -v "$dep" >/dev/null || { echo "Missing $dep" >&2; exit 1; }
done
python3 -I -c 'import sys; sys.exit(sys.version_info < (3, 8))' || { echo "Python 3.8+ required." >&2; exit 1; }
expected='812959b3ee12310e12de487668b7ea4362f7e98e1f9191dcdede830bfb6a0219'
source_url='https://raw.githubusercontent.com/aliisudo/frp-manager/v1.0.0/frp-manager'
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
printf '\n  FRP MANAGER    v1.0.0    |    @ali_sudo_of\n\n'
args=()
if [[ ${1:-} == --offline ]]; then
    [[ -n ${2:-} ]] || { echo "Provide the offline bundle directory." >&2; exit 1; }
    cp -- "$2/frp-manager" "$tmp/frp-manager"
    args=(--offline "$2")
    shift 2
else
    curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 3 --connect-timeout 15 --max-time 120 -o "$tmp/frp-manager" "$source_url"
fi
[[ $# == 0 || ( $# == 1 && $1 == --no-menu ) ]] || { echo "Usage: bash frp-setup.sh [--offline DIR] [--no-menu]" >&2; exit 1; }
printf '%s  %s\n' "$expected" "$tmp/frp-manager" | sha256sum --check --status || { echo "Manager checksum mismatch." >&2; exit 1; }
python3 -I "$tmp/frp-manager" install "${args[@]}"
if [[ $# == 0 && -t 0 ]]; then
    /usr/local/bin/frp-manager
else
    echo "Open the menu with frp-manager"
fi
