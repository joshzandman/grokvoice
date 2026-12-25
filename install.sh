#!/bin/bash
# Wrapped in a function so `curl | bash` reads the full script before running.

grokvoice_install() {
  set -euo pipefail

  local repo_url="https://github.com/joshzandman/grokvoice.git"
  local app_dest="/Applications/GrokVoice.app"
  local brew=""
  local repo_root=""
  local script_path=""
  local candidate=""

  GROKVOICE_CLEANUP_DIR=""
  cleanup() {
    if [[ -n "${GROKVOICE_CLEANUP_DIR:-}" && -d "$GROKVOICE_CLEANUP_DIR" ]]; then
      rm -rf "$GROKVOICE_CLEANUP_DIR"
    fi
  }
  trap cleanup EXIT

  if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "GrokVoice is a macOS app. This installer only runs on macOS."
    exit 1
  fi

  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Xcode Command Line Tools are required. Install them with:"
    echo "  xcode-select --install"
    exit 1
  fi

  if command -v brew >/dev/null 2>&1; then
    brew="$(command -v brew)"
  elif [[ -x /opt/homebrew/bin/brew ]]; then
    brew="/opt/homebrew/bin/brew"
  elif [[ -x /usr/local/bin/brew ]]; then
    brew="/usr/local/bin/brew"
  fi

  if [[ -z "$brew" ]]; then
    echo "Homebrew is required. Install it with:"
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
  fi

  eval "$("$brew" shellenv)"

  script_path="${BASH_SOURCE[0]:-}"
  if [[ -n "$script_path" && -f "$script_path" ]]; then
    candidate="$(cd "$(dirname "$script_path")" && pwd)"
    if [[ -x "$candidate/setup.sh" && -x "$candidate/build-app.sh" && -f "$candidate/Sources/main.swift" ]]; then
      repo_root="$candidate"
    fi
  fi
  if [[ -z "$repo_root" && -x ./setup.sh && -x ./build-app.sh && -f ./Sources/main.swift ]]; then
    repo_root="$(pwd)"
  fi

  if [[ -z "$repo_root" ]]; then
    if ! command -v git >/dev/null 2>&1; then
      echo "git is required to install GrokVoice."
      exit 1
    fi
    GROKVOICE_CLEANUP_DIR="$(mktemp -d)"
    echo "Downloading GrokVoice…"
    git clone --depth 1 "$repo_url" "$GROKVOICE_CLEANUP_DIR/grokvoice"
    repo_root="$GROKVOICE_CLEANUP_DIR/grokvoice"
  fi

  cd "$repo_root"

  echo "Checking whisper-cpp and local wake-word model…"
  ./setup.sh

  echo "Building GrokVoice.app…"
  ./build-app.sh

  if [[ ! -d "$repo_root/GrokVoice.app" ]]; then
    echo "Build finished, but GrokVoice.app was not created."
    exit 1
  fi

  if [[ ! -w /Applications ]]; then
    echo "Cannot write to /Applications. Move GrokVoice.app there manually, or re-run with an account that can."
    exit 1
  fi

  if pgrep -x GrokVoice >/dev/null 2>&1; then
    pkill -x GrokVoice >/dev/null 2>&1 || true
    sleep 0.4
  fi

  rm -rf "$app_dest"
  ditto "$repo_root/GrokVoice.app" "$app_dest"
  xattr -dr com.apple.quarantine "$app_dest" >/dev/null 2>&1 || true

  echo ""
  echo "Installed to /Applications/GrokVoice.app"
  echo ""
  echo "First-time setup (2 quick macOS permissions):"
  echo "  1. Allow Microphone access when prompted (used 100% locally for 'Hey Grok')."
  echo "  2. Enable GrokVoice in System Settings -> Privacy & Security -> Accessibility."
  echo ""
  echo "Tip: Say 'Hey Grok', wait for the soft go-ahead ding, and talk. Press Esc or Option+Shift+Space to end the call."
  open "$app_dest"
}

grokvoice_install "$@"
