#!/bin/bash
# Obsidian portabile per Linux: programma e vault sulla chiavetta
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
VAULT="$DIR/vault"
TMP="$(mktemp -d /tmp/obsidian-XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/config/obsidian"
echo "{\"vaults\":{\"a1b2c3d4e5f60718\":{\"path\":\"$VAULT\",\"ts\":$(date +%s)000,\"open\":true}}}" \
  > "$TMP/config/obsidian/obsidian.json"

APP="$DIR/app-linux"
if [ ! -x "$APP/obsidian" ]; then
  cp -r "$APP" "$TMP/app"
  chmod +x "$TMP/app/obsidian" "$TMP/app/chrome_crashpad_handler" 2>/dev/null
  APP="$TMP/app"
fi

XDG_CONFIG_HOME="$TMP/config" "$APP/obsidian" --no-sandbox
