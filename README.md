# GrokVoice

![GrokVoice for macOS](docs/grokvoice-banner.png)

Hands-free **"Hey Grok"** wake word and global voice hotkey for the **Grok Bot** macOS desktop app.

Runs 100% locally on your Mac using `whisper.cpp` (tiny.en, ~31 MB) — zero extra API calls, zero cloud audio streaming while idle, and works even if Apple Siri & Dictation are turned off.

## Features

- **Hands-free "Hey Grok" wake word** — listens locally on your Mac with `whisper.cpp`, triggers Grok Bot's voice chat in the background, and plays a soft *"go ahead"* ding the moment Grok Bot's live mic connects.
- **Global hotkey** — press `⌥⇧Space` (Option + Shift + Space) anywhere on your Mac to start or stop Grok Bot voice chat. Customizable from the menu bar.
- **Press `Esc` to hang up** — temporarily binds `Esc` only while a voice call is active, and automatically releases it (and resumes wake-word listening) if you end the call inside Grok Bot instead.
- **Stays in the background** — triggers voice chat silently without stealing window focus from what you're working on.
- **Menu bar controls** — toggle `"Hey Grok"` listening, switch between always targeting your main `Grok Bot` chat or the currently open chat, keep Grok Bot in the background, and Launch at Login.

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/joshzandman/grokvoice/main/install.sh | bash
```

The installer checks for Homebrew, installs `whisper-cpp`, downloads the 31 MB local `ggml-tiny.en-q5_1.bin` model, compiles `GrokVoice.app` locally on your Mac, and installs it to `/Applications/GrokVoice.app`.

## Requirements

- macOS 13 or later
- [Grok Bot](https://grok.com) desktop app installed in `/Applications/Grok Bot.app`
- Xcode Command Line Tools (`xcode-select --install`)
- Homebrew (`https://brew.sh`)

## First-Time Permissions

1. **Microphone** — macOS prompts on first launch so GrokVoice can listen locally for `"Hey Grok"`. Audio never leaves your Mac.
2. **Accessibility** — enable **GrokVoice** in **System Settings → Privacy & Security → Accessibility** so it can click Grok Bot's *Start voice chat* / *End call* controls in the background.

## Manual Build

```bash
git clone https://github.com/joshzandman/grokvoice.git
cd grokvoice
./setup.sh
./build-app.sh
open GrokVoice.app
```

## Notes

- **How it connects to Grok Bot:** GrokVoice uses macOS Accessibility (`AXUIElement`) to trigger the `Start voice chat` and `End call` buttons inside the Grok Bot desktop app. If a future Grok Bot desktop update renames those button labels, GrokVoice will need a quick update.
- **Closing the Grok Bot window with the red X:** Keeping Grok Bot minimized or behind other windows lets GrokVoice start voice chat silently in the background. If you close Grok Bot's window completely with the red X (`⌘W`), Grok Bot tears down its UI until a window reopens, so GrokVoice will briefly reopen it to start the call.
- **Logs:** Diagnostic logs are written to `/tmp/grokvoice.log`.

## License

MIT — see [LICENSE](LICENSE).
