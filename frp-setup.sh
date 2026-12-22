#!/usr/bin/env bash
# aliisudo | @ali_sudo_of | manager v1.1.0
set -euo pipefail
umask 077
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
[[ $EUID -eq 0 ]] || { echo "Run as root." >&2; exit 1; }
[[ -d /run/systemd/system ]] || { echo "A systemd host is required." >&2; exit 1; }
for dep in python3 sha256sum mktemp systemctl; do
    command -v "$dep" >/dev/null || { echo "Missing $dep" >&2; exit 1; }
done
python3 -I -c 'import sys; sys.exit(sys.version_info < (3, 8))' || { echo "Python 3.8+ required." >&2; exit 1; }
expected='e1e3ed02744f85c7946820ec8decc5c3d8f71e44d6cd5ccdfbe72dac38a7a4f8'
source_url='https://raw.githubusercontent.com/aliisudo/frp-manager/v1.1.0/frp-manager'
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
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
if [[ ${1:-} == --no-menu ]]; then
    python3 -I "$tmp/frp-manager" install "${args[@]}"
    echo "Open the menu with frp-manager"
elif [[ -t 0 ]]; then
    python3 -I "$tmp/frp-manager" menu "${args[@]}"
else
    echo "Run interactively with bash frp-setup.sh or use --no-menu to install." >&2
    exit 1
fi
