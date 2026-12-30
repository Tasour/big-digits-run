#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CFG="$HOME/.Garmin/ConnectIQ/current-sdk.cfg"
SDK_BIN="$(cat "$CFG")/bin"
mkdir -p bin
"$SDK_BIN/monkeyc" -d fr955 -f monkey.jungle -o bin/big-digits-run-fr955.prg -y developer_key.der -r
echo "OK: bin/big-digits-run-fr955.prg"
