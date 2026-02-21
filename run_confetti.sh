#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SWIFT_FILE="$SCRIPT_DIR/ConfettiLauncher.swift"
CACHE_DIR="${alfred_workflow_cache:-$HOME/Library/Caches/com.runningwithcrayons.Alfred/Workflow Data/com.geekmai.confetti}"
BIN_FILE="$CACHE_DIR/confetti-launcher"

mkdir -p "$CACHE_DIR"

if [[ ! -x "$BIN_FILE" || "$SWIFT_FILE" -nt "$BIN_FILE" ]]; then
  /usr/bin/swiftc "$SWIFT_FILE" -o "$BIN_FILE"
fi

"$BIN_FILE" >/dev/null 2>&1 & disown
