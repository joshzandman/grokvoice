#!/bin/bash
set -euo pipefail

MODEL_DIR="$HOME/Library/Application Support/GrokVoice"
MODEL_FILE="$MODEL_DIR/ggml-tiny.en-q5_1.bin"
MODEL_URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-tiny.en-q5_1.bin"

if command -v brew >/dev/null 2>&1; then
  BREW="$(command -v brew)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  BREW="/opt/homebrew/bin/brew"
elif [[ -x /usr/local/bin/brew ]]; then
  BREW="/usr/local/bin/brew"
else
  echo "Homebrew is required. Install it from https://brew.sh and re-run ./setup.sh"
  exit 1
fi

eval "$("$BREW" shellenv)"

if ! command -v whisper-cli >/dev/null 2>&1; then
  echo "Installing whisper-cpp via Homebrew…"
  brew install whisper-cpp
else
  echo "whisper-cli already installed: $(command -v whisper-cli)"
fi

mkdir -p "$MODEL_DIR"
if [[ ! -f "$MODEL_FILE" ]]; then
  echo "Downloading local Whisper tiny.en model (~31 MB)…"
  curl -fsSL "$MODEL_URL" -o "${MODEL_FILE}.tmp"
  mv "${MODEL_FILE}.tmp" "$MODEL_FILE"
else
  echo "Whisper model already present: $MODEL_FILE"
fi
