<p align="center">
  <img src="assets/banner.png" alt="Claude, out loud. Your answers, spoken in the voice you pick." width="100%">
</p>

<p align="center">
  <b>English</b> · <a href="README.id.md">Bahasa Indonesia</a>
</p>

# talking-claude-mod

Claude Code finishes a task, and you hear about it. This mod reads each answer out loud with [Fish Audio](https://fish.audio) voices, so you can look away from the screen while it works.

```
/talk                      speak with your default voice
/talk spongebob, cheerful  search a voice by name and give it a mood
/talk off                  silence
```

Works on Windows. **macOS and Linux support is new and not yet tested on a real machine**, so [reports are welcome](https://github.com/hilmifuadi/talking-claude-mod/issues). Tested on Windows with Claude Code 2.1 in the desktop app.

## Install

**1. Add the mod.** In a terminal Claude Code session:

```
/plugin install talking-claude-mod --marketplace hilmifuadi/talking-claude-mod
```

Or clone it straight into your skills folder (also covers the desktop app):

```powershell
git clone https://github.com/hilmifuadi/talking-claude-mod "$HOME\.claude\skills\talking-claude-mod"
```

On macOS or Linux:

```bash
git clone https://github.com/hilmifuadi/talking-claude-mod ~/.claude/skills/talking-claude-mod
```

**2. Get a Fish Audio API key.**

1. [Sign up or log in](https://fish.audio/app/developers/get-started/) to Fish Audio. No credit card needed to start.
2. On the developer page, create a new API key.
3. Copy it right away and keep it private.

Then run this in your own PowerShell, with your key in place of `your-key`. Never paste the key into a chat. New to PowerShell? See the [FAQ](#faq).

```powershell
[Environment]::SetEnvironmentVariable('FISH_API_KEY', 'your-key', 'User')
```

**On macOS or Linux**, skip PowerShell and save the key in a settings file instead:

```bash
mkdir -p ~/.config/talk
cat > ~/.config/talk/env <<'END'
FISH_API_KEY='your-key'
# optional presets
TALK_VOICES='default-id,preset-1-id,preset-2-id'
END
chmod 600 ~/.config/talk/env
```

Playback uses `afplay` on macOS. On Linux, install `mpv`, `ffmpeg` or `mpg123`. Both need `bash` and `curl`.

**3. Reload** with `/reload-plugins` or start a new session, then type `/talk`.

## Commands

| You type | What happens |
| --- | --- |
| `/talk` | Voice on, default voice, no style |
| `/talk 1` | Preset 1 (also 2 to 9) |
| `/talk spongebob` | Most used voice matching that name |
| `/talk <32-character id>` | That exact voice |
| `/talk , calm and slow` | Default voice with a style |
| `/talk 2, excited` | Preset 2 with a style |
| `/talk off` | Voice off |

The comma matters: whatever comes before it is a voice, whatever comes after is a style. Your last choice is remembered. How strongly a style comes through depends on the voice.

## Your own presets

Pick voices on [fish.audio](https://fish.audio), copy their IDs, and list them comma-separated. The first is the default, the next ones are `/talk 1`, `/talk 2`, and so on.

```powershell
[Environment]::SetEnvironmentVariable('TALK_VOICES', 'default-id,preset-1-id,preset-2-id', 'User')
```

On macOS and Linux, set `TALK_VOICES` in `~/.config/talk/env`.

Without this, `/talk` uses Fish Audio's default voice.

## Long answers

Listening to a diff is nobody's idea of fun.

- While the voice is on, Claude is asked to open long answers with a short spoken summary, followed by a `Details below:` line. Only the summary is read.
- Code blocks, tables and links are never read.
- Reading stops at 600 characters, at the end of a sentence.

The summary rule is an instruction to the model, so it can miss now and then.

## Privacy and cost

Read this before you switch it on.

- **The text of each spoken answer is sent to Fish Audio.** Their [terms](https://fish.audio/terms/) allow using content and usage data to improve their models. Turn it off around confidential work. The voice is off until you ask for it.
- The default model is `s3-pro-free`, [listed at $0](https://docs.fish.audio/developer-guide/models-pricing/pricing-and-rate-limits) as of December 2026 under fair-use limits that Fish Audio does not publish. Prices can change, so check your dashboard.
- Set `FISH_MODEL` to use another model. Paid models bill your API balance.
- Many community voices imitate real people. Use them responsibly, and never to pass off audio as something that person said.

## Known limits

- macOS and Linux playback has not been tested on a real machine.
- On Windows, a short pause comes before each answer. It wakes sleeping speakers so the first word is not cut off.
- Two answers in quick succession can talk over each other.
- No key, no sound: errors show as a toast starting with `talk:`.

## Rather build your own?

<details>
<summary>Paste this prompt into Claude Code</summary>

```text
Build a global Claude Code mod in ~/.claude/skills/talk/ that reads your answers aloud with Fish Audio TTS. I'm on Windows.

How it works:
- A PowerShell script calls POST https://api.fish.audio/v1/tts (header model: s3-pro-free, format mp3) and plays the file with winmm mciSendString. Text goes in through stdin as UTF-8.
- The API key comes from the FISH_API_KEY env var. Never ask me to paste it into the chat.
- The voice is off by default, because answer text is sent to Fish Audio.

Command:
- /talk                      on, default voice
- /talk off                  off
- /talk <id|name>, <style>   pick a voice (search names with GET /model) and a speaking style

Reading:
- Skip code blocks, tables and links. At most 600 characters, cut at the end of a sentence.
- While on, add a system prompt rule: long answers open with a short summary, then a "Details below:" line. Read only up to that line.
- Playback must not block the turn. Show a toast if it fails.

Then validate and test the mod, check the current Fish Audio docs for the free model name, and tell me how to set the key.
```

</details>

## FAQ

<details>
<summary><b>How do I get a Fish Audio API key?</b></summary>

1. Open [fish.audio](https://fish.audio/app/developers/get-started/) and sign up or log in.
2. Go to the developer page and create a new API key.
3. Copy it right away. Treat it like a password.

</details>

<details>
<summary><b>I'm not a tech person. How do I run that PowerShell command?</b></summary>

1. Press the Windows key, type `powershell`, and open **Windows PowerShell**.

<img src="assets/powershell-search.png" alt="Windows search showing Windows PowerShell as the best match" width="480">

2. Copy this line and paste it into the window (right-click pastes):

```powershell
[Environment]::SetEnvironmentVariable('FISH_API_KEY', 'your-key', 'User')
```

3. Replace `your-key` with your API key. Keep the quotes around it.

<img src="assets/powershell-set-key.png" alt="The command in PowerShell, with the API key placed between the quotes" width="100%">

4. Press **Enter**. No message means it worked. Close the window.

The key is saved to your Windows account, so you only do this once. It survives restarts.

</details>

<details>
<summary><b>I did all that and there is still no sound.</b></summary>

- Did you type `/talk`? The voice is off until you do.
- Run `/reload-plugins` or start a new session.
- Check that your speakers are not muted.
- Look for a message starting with `talk:`. It says what went wrong.

</details>

## License

[MIT](LICENSE). An independent project, not affiliated with Anthropic or Fish Audio.
