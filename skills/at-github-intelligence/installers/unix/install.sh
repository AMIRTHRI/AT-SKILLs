#!/usr/bin/env bash
set -euo pipefail
REPO="${AT_GITHUB_REPOSITORY:-AMIRTHRI/AT-GITHUB-INTELLIGENCE}"
SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -n "${AT_SKILLS_HOME:-}" ]]; then DEST="$AT_SKILLS_HOME"; elif [[ -n "${PREFIX:-}" && "$PREFIX" == *com.termux* ]]; then DEST="$PREFIX/opt/at-github-intelligence/skills"; else DEST="${HOME}/.at-github-intelligence/skills"; fi
mkdir -p "$DEST"
UPDATED=0
install_bundle() {
  local bundle="$1" temp
  temp="$(mktemp -d)"
  if command -v unzip >/dev/null 2>&1; then unzip -q "$bundle" -d "$temp"; else python3 -m zipfile -e "$bundle" "$temp"; fi
  local root="$temp/AT-GITHUB-INTELLIGENCE"
  [[ -f "$root/SKILL.md" ]] || { rm -rf "$temp"; echo "Invalid bundle: SKILL.md missing" >&2; return 1; }
  mkdir -p "$DEST/at-github-intelligence"
  cp -R "$root/." "$DEST/at-github-intelligence/"
  if [[ -d "$root/skills" ]]; then for item in "$root"/skills/*; do [[ -d "$item" && -f "$item/SKILL.md" ]] && cp -R "$item" "$DEST/"; done; fi
  rm -rf "$temp"
}
if command -v curl >/dev/null 2>&1 && [[ "${AT_SKIP_UPDATE:-0}" != 1 ]]; then
  tmp="$(mktemp)"
  if curl -fsSL --max-time 25 "https://api.github.com/repos/$REPO/releases/latest" -o "$tmp"; then
    url="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(next((a["browser_download_url"] for a in d.get("assets",[]) if a["name"]=="AT-GITHUB-INTELLIGENCE.zip"), ""))' "$tmp" 2>/dev/null || true)"
    if [[ -n "$url" ]]; then bundle="$(mktemp)"; if curl -fsSL --max-time 60 "$url" -o "$bundle"; then install_bundle "$bundle"; UPDATED=1; fi; rm -f "$bundle"; fi
  fi
  rm -f "$tmp"
fi
if [[ "$UPDATED" != 1 ]]; then
  if [[ -d "$SOURCE/skills" ]]; then for item in "$SOURCE"/skills/*; do [[ -d "$item" && -f "$item/SKILL.md" ]] && cp -R "$item" "$DEST/"; done; fi
  if [[ -f "$SOURCE/SKILL.md" ]]; then mkdir -p "$DEST/at-github-intelligence"; cp -R "$SOURCE/." "$DEST/at-github-intelligence/"; fi
fi
export AT_SKILLS_HOME="$DEST"
python3 "$DEST/at-github-intelligence/app/at_launcher.py"
