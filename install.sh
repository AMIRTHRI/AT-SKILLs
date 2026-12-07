#!/usr/bin/env bash
set -Eeuo pipefail
REPO_URL="${AT_SKILLS_REPO_URL:-https://github.com/AMIRTHRI/AT-SKILLs.git}"
BRANCH="${AT_SKILLS_BRANCH:-main}"
ROOT="${AT_SKILLS_HOME:-${HOME}/.agents/skills}"
TMP=""
RED=$'\033[38;2;255;35;35m'; RESET=$'\033[0m'; DIM=$'\033[2m'
label(){ printf "\n${RED}╭─────────────────────────────────────────────╮${RESET}\n${RED}│ AT  |  PROGRAMMER : AMIR TAHERI              │${RESET}\n${RED}╰─────────────────────────────────────────────╯${RESET}\n"; }
bar(){ local p="$1" w=28 n; n=$((p*w/100)); printf "\r${RED}["; for ((i=0;i<w;i++)); do if ((i<n)); then printf '█'; else printf '░'; fi; done; printf "] %3d%%${RESET}" "$p"; }
step(){ bar "$1"; printf "  %s\n" "$2"; }
cleanup(){ [[ -z "$TMP" ]] || rm -rf "$TMP"; }; trap cleanup EXIT
label
command -v git >/dev/null || { echo 'ERROR: git is required. Install Git and retry.' >&2; exit 2; }
mkdir -p "$ROOT"
step 8 'Checking platform and prerequisites'
case "$(uname -s)" in Linux*) OS=Linux;; Darwin*) OS=macOS;; *) echo 'Use install.ps1 on Windows.'; exit 2;; esac
step 20 "Detected $OS; target: $ROOT"
TMP="$(mktemp -d)"
git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$TMP/repo" >/dev/null 2>&1 || { echo 'Clone failed. Check network, repository URL, and branch.' >&2; exit 3; }
step 48 'Reading skill catalog'
CAT="$TMP/repo/skills"
[[ -d "$CAT" ]] || { echo 'Repository has no skills/ directory.' >&2; exit 4; }
mapfile -t SKILLS < <(find "$CAT" -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' | sort)
((${#SKILLS[@]})) || { echo 'No installable SKILL.md found.' >&2; exit 5; }
step 62 "Found ${#SKILLS[@]} skill package(s)"
for src in "${SKILLS[@]}"; do
  name="$(basename "$src")"; dest="$ROOT/$name"; stage="$ROOT/.${name}.staging.$$"
  rm -rf "$stage"; mkdir -p "$stage"; cp -R "$src"/. "$stage"/
  [[ -s "$stage/SKILL.md" ]] || { echo "Invalid skill: $name" >&2; rm -rf "$stage"; exit 6; }
  rm -rf "$dest"; mv "$stage" "$dest"
done
step 88 'Installing all current skills; future folders are discovered automatically'
bar 100; printf '\n'
echo "Installed ${#SKILLS[@]} skill(s) into: $ROOT"
echo 'Reload your agent or start a new session if required by the host.'
echo 'GitHub: https://github.com/AMIRTHRI/AT-SKILLs'
