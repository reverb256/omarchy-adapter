#!/usr/bin/env bash
# Read-only doctor: checks presence and shape only. Writes nothing,
# starts nothing, prints no secret values and no environment values.
set -u
cd "$(dirname "$0")/.." || exit 2
fail=0
note() { printf '%s %s\n' "$1" "$2"; }
check_cmd() {
  if command -v "$1" >/dev/null 2>&1; then note ok "command found: $1";
  elif [ "${2:-required}" = optional ]; then note unknown "optional command missing: $1";
  else note missing "required command missing: $1"; fail=1; fi
}
check_file() {
  if [ -f "$1" ]; then note ok "file present: $1";
  else note missing "file missing: $1"; fail=1; fi
}
check_manifest() {
  check_file manifest.json
  [ -f manifest.json ] || return 0
  if command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import json,sys; m=json.load(open("manifest.json")); assert m["schemaVersion"]==1; assert m["id"]; assert m["entryPoints"]' 2>/dev/null; then
      note ok "manifest.json parses with schemaVersion, id, entryPoints"
    else
      note missing "manifest.json does not parse or lacks required keys"; fail=1
    fi
  else
    note unknown "python3 missing, manifest not parsed"
  fi
}

check_manifest
check_file Service.qml
check_file install.sh
check_file bin/omarchy-rgb-mode
check_cmd curl
check_cmd awk
check_cmd openrgb optional
mode_file="$HOME/.config/omarchy/rgb-mode"
if [ -f "$mode_file" ]; then
  mode="$(tr -d '[:space:]' < "$mode_file")"
  case "$mode" in
    static|breathing|spectrum) note ok "rgb-mode holds a supported value" ;;
    *) note missing "rgb-mode holds an unsupported value"; fail=1 ;;
  esac
else
  note ok "rgb-mode absent, default static applies"
fi

if [ "$fail" -eq 0 ]; then note ok "doctor: no required item missing"; else note missing "doctor: required items missing above"; fi
exit "$fail"
