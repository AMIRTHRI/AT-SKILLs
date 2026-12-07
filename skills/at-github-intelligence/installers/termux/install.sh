#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
pkg install -y python curl unzip
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../unix" && pwd)"
exec bash "$SCRIPT_DIR/install.sh" "$@"
