# claude-telegram-voice (Groq edition)

Talk to Claude Code from your phone. Send voice messages in any language — they're transcribed automatically and forwarded to your session.

This is a fork of [`BeinerChes/claude-telegram-voice`](https://github.com/BeinerChes/claude-telegram-voice) (itself a fork of the [official Telegram channel plugin](https://github.com/anthropics/claude-plugins-official/tree/main/external_plugins/telegram)) with one change: **voice transcription uses [Groq Speech-to-Text](https://console.groq.com/docs/speech-to-text) (`whisper-large-v3`) instead of OpenAI Whisper.** Everything else works exactly like the original.

## What it does

- **Voice messages** → automatically transcribed via Groq STT and forwarded as text. Multilingual with auto-detection (99+ languages).
- **Text, photos, documents** → forwarded to Claude Code as-is.
- **Replies, reactions, file attachments** → Claude can send all of these back to you on Telegram.
- **Access control** → pairing codes, allowlists, group support — same security model as the official plugin.

Voice transcription costs $0.111/hour of audio (`whisper-large-v3`). The cheaper/faster `whisper-large-v3-turbo` ($0.04/hour) is available via `GROQ_STT_MODEL`.

## Quick start

### Prerequisites

- [Claude Code](https://claude.com/claude-code) v2.1.80+, logged in via claude.ai
- [Bun](https://bun.sh) runtime
- A Telegram bot token (free, from [@BotFather](https://t.me/BotFather))
- A Groq API key (for voice transcription — [console.groq.com](https://console.groq.com))

### 1. Create a Telegram bot

Message [@BotFather](https://t.me/BotFather): `/newbot`, give it a name and username, copy the token.

### 2. Install the plugin (local)

```
/plugin marketplace add emeasee/claude-telegram-voice-groq
/plugin install telegram-voice@claude-telegram-voice
```

### 3. Configure

```
/telegram-voice:configure YOUR_BOT_TOKEN_HERE
/telegram-voice:configure groq gsk_YOUR_GROQ_KEY_HERE
```

### 4. Start a session with the channel

```bash
claude --dangerously-load-development-channels plugin:telegram-voice@claude-telegram-voice
```

### 5. Pair your Telegram account

1. DM your bot — it replies with a 6-character code.
2. Run: `/telegram-voice:access pair <code>`.

### 6. Lock it down

```
/telegram-voice:access policy allowlist
```

## Configuration files

All state lives in `~/.claude/channels/telegram/`:

| File | Purpose |
|---|---|
| `.env` | `TELEGRAM_BOT_TOKEN`, `GROQ_API_KEY`, optional `GROQ_STT_MODEL` |
| `access.json` | Allowlist, pairing codes, group policies |
| `inbox/` | Downloaded photos and attachments |

If `GROQ_API_KEY` is already exported in the shell that launches Claude Code, transcription works without writing it to `.env` (real env wins).

## How voice transcription works

1. You send a voice message on Telegram.
2. The plugin downloads the `.ogg` audio file.
3. Sends it to the Groq STT API (`https://api.groq.com/openai/v1/audio/transcriptions`, `whisper-large-v3`).
4. Forwards the transcribed text to Claude as `[Voice]: your words here`.
5. Cleans up the audio file.

Groq STT auto-detects the language. If `GROQ_API_KEY` is not set, voice messages arrive as `(voice message)` with no transcription; everything else works normally.

## Privacy

Audio is processed on Groq's servers (US). Groq's Services Agreement forbids training on API inputs/outputs, and customer data is not retained by default. Enable **Zero Data Retention** in the Groq console (Data Controls) to remove even the abuse-monitoring log window.

## Credit

Forked from [`BeinerChes/claude-telegram-voice`](https://github.com/BeinerChes/claude-telegram-voice). MIT.

## License

MIT
