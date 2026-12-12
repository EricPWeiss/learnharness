#!/usr/bin/env bash
# Run the original LearnHarness runtime on an Android-hosted GNU/Linux environment.
# This does not modify the desktop application or import the earlier preview's data.
set -euo pipefail
umask 077
cd "$(dirname "${BASH_SOURCE[0]}")/.."

profile="${HOME}/.local/share/learnharness-android"
credentials="${HOME}/.config/learnharness-android"
export LH_DATA_DIR="$profile"
export LH_AUTH_FILE="$credentials/auth.json"
# The browser runtime does not need the Electron desktop binary.
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export NEXT_TELEMETRY_DISABLED=1

check() {
  for cmd in node npm git; do
    command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; return 1; }
  done
  node -e 'if(process.platform !== "linux" || Number(process.versions.node.split(".")[0]) !== 26) { console.error("Expected GNU/Linux Node.js 26. Run inside the PRoot Node image, not Termux directly."); process.exit(1); } console.log("Node", process.version, process.platform, process.arch)'
  npm --version
  git --version
  df -h .
}

case "${1:-check}" in
  check) check ;;
  setup)
    check
    mkdir -p "$profile" "$credentials"
    chmod 700 "$profile" "$credentials"
    echo "[1/2] Installing locked application dependencies"
    npm ci --no-audit --no-fund
    echo "[2/2] Preparing original LearnHarness plugins"
    npm run plugins:setup
    echo "Setup complete. Run: bash mobile/android-runtime.sh start"
    ;;
  start)
    check
    if [[ ! -d node_modules ]]; then
      echo "Run setup first: bash mobile/android-runtime.sh setup" >&2
      exit 1
    fi
    mkdir -p "$profile" "$credentials"
    chmod 700 "$profile" "$credentials"
    echo "Opening original LearnHarness engine on http://127.0.0.1:3000"
    echo "Private profile: $profile"
    echo "Keep this process running while using Chrome."
    exec npm run dev -- -H 127.0.0.1 -p 3000
    ;;
  *)
    echo "Usage: bash mobile/android-runtime.sh {check|setup|start}" >&2
    exit 2
    ;;
esac
