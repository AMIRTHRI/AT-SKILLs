#!/usr/bin/env bash
set -Eeuo pipefail

REPO_URL="${AT_SKILLS_REPO_URL:-https://github.com/AMIRTHRI/AT-SKILLs.git}"
BRANCH="${AT_SKILLS_BRANCH:-main}"
ROOT="${AT_SKILLS_HOME:-${HOME}/.agents/skills}"
TMP=""
RESET=$'\033[0m'

label() {
  printf '\n\033[38;2;255;30;30m╭──────────────────────────────────────────────╮%s\n' "$RESET"
  printf '\033[38;2;255;30;30m│ AT | PROGRAMMER : AMIR TAHERI                │%s\n' "$RESET"
  printf '\033[38;2;255;30;30m╰──────────────────────────────────────────────╯%s\n' "$RESET"
  printf '\033[38;2;255;30;30mGitHub: https://github.com/AMIRTHRI/AT-SKILLs%s\n' "$RESET"
}
bar() {
  local percent="$1" width=28 filled i red
  filled=$((percent * width / 100))
  printf '\r['
  for ((i=0; i<width; i++)); do
    if ((i < filled)); then
      red=$((105 + (150 * i / (width - 1))))
      printf '\033[38;2;%d;0;0m█' "$red"
    else
      printf '\033[38;2;75;25;25m░'
    fi
  done
  printf '%s] %3d%%' "$RESET" "$percent"
}
step() { bar "$1"; printf '  %s\n' "$2"; }
cleanup() { [ -z "$TMP" ] || rm -rf "$TMP"; }
trap cleanup EXIT

label
command -v git >/dev/null 2>&1 || { echo 'ERROR: Git is required.' >&2; exit 2; }
mkdir -p "$ROOT"
step 8 'Checking platform and prerequisites'
case "$(uname -s)" in
  Linux*) OS="Linux" ;;
  Darwin*) OS="macOS" ;;
  *) echo 'Unsupported platform. Use install.ps1 on Windows.' >&2; exit 2 ;;
esac
step 20 "Detected $OS; target: $ROOT"
TMP="$(mktemp -d)"
git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$TMP/repo" >/dev/null 2>&1 || {
  echo 'Clone failed. Check network, repository URL, branch, and permissions.' >&2
  exit 3
}

CAT="$TMP/repo/skills"
[ -d "$CAT" ] || { echo 'Repository has no skills/ directory.' >&2; exit 4; }
COUNT=0
for src in "$CAT"/*; do
  [ -d "$src" ] || continue
  [ -s "$src/SKILL.md" ] || continue
  COUNT=$((COUNT + 1))
done
[ "$COUNT" -gt 0 ] || { echo 'No installable SKILL.md found.' >&2; exit 5; }
step 48 "Discovered $COUNT skill package(s)"

mapfile -t SKILLS < <(find "$CAT" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -print | sort)
printf '\nAvailable skills:\n'
for i in "${!SKILLS[@]}"; do printf '  %2d. %s\n' "$((i + 1))" "$(basename "$(dirname "${SKILLS[$i]}")")"; done
printf '   0. Exit\n'
read -r -p 'Choose number(s), comma-separated, or A for all: ' SELECTION
[[ "$SELECTION" != "0" ]] || exit 0
SELECTED=()
if [[ "$SELECTION" =~ ^[Aa]$ ]]; then
  SELECTED=("${SKILLS[@]}")
else
  IFS=',' read -r -a PICKS <<< "$SELECTION"
  for pick in "${PICKS[@]}"; do
    pick="${pick//[[:space:]]/}"
    [[ "$pick" =~ ^[0-9]+$ ]] && ((pick >= 1 && pick <= ${#SKILLS[@]})) || { echo "Invalid choice: $pick" >&2; exit 8; }
    SELECTED+=("${SKILLS[$((pick - 1))]}")
  done
fi
[[ "${#SELECTED[@]}" -gt 0 ]] || { echo 'No skills selected.'; exit 0; }

DONE=0
for skill_file in "${SELECTED[@]}"; do
  src="$(dirname "$skill_file")"
  name="$(basename "$src")"
  dest="$ROOT/$name"
  stage="$ROOT/.${name}.staging.$$"
  backup="$ROOT/.${name}.backup.$$"
  rm -rf "$stage" "$backup"
  mkdir -p "$stage"
  cp -R "$src"/. "$stage"/
  [ -s "$stage/SKILL.md" ] || { echo "Invalid skill: $name" >&2; rm -rf "$stage"; exit 6; }

  if [ -e "$dest" ]; then mv "$dest" "$backup"; fi
  if mv "$stage" "$dest"; then
    rm -rf "$backup"
  else
    [ ! -e "$backup" ] || mv "$backup" "$dest"
    echo "Could not install $name; previous version restored." >&2
    exit 7
  fi
  DONE=$((DONE + 1))
  PERCENT=$((48 + DONE * 47 / COUNT))
  step "$PERCENT" "Installed $name"
done

bar 100
printf '\nInstalled %s skill(s) into: %s\n' "$COUNT" "$ROOT"
echo 'Future skill folders containing SKILL.md are discovered automatically on the next run.'
echo 'Reload your agent or start a new session if required by the host.'
