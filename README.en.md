<p align="center"><a href="README.md">简体中文</a> &nbsp; | &nbsp; <strong>English</strong></p>

![Jarvis? Turn Skydive into your own Jarvis. The dial shows the waveform of the included chime.](assets/cover-en.png)

# Say “Jarvis” to start a voice session on your Mac

In *Iron Man*, Tony Stark can call out “Jarvis” and keep both hands on whatever he’s building. I wanted that.

One night, tucked into bed, I realized I was about six feet away from living that dream.

**That’s how far I’d have to walk to click the mic button.**

So I built a little launcher for **Skydive in ChatGPT for Mac**. Say “Jarvis” or a phrase you pick, and it starts voice mode. You get to stay under the covers.

> **You** “Jarvis?”<br>
> **Mac** [A soft electronic hum](assets/chime.wav)<br>
> **Skydive** `Listening`<br>
> **You** “Open Calculator. Let’s see how many paychecks I’m going to need for that suit.”

For the first test, “Open Calculator” will do. The suit can wait until payday.

[Set up](#setup) · [Change the name or sound](#sound) · [Troubleshoot](#help) · [Permissions and removal](SECURITY.en.md) · [Read the Swift source](Sources/SkydiveVoice.swift)

## What happens when you say “Jarvis”?

![Voice Control hears Jarvis. Shortcuts opens the launcher, which requests Start Voice. Wait for Listening before speaking.](assets/voice-path.svg)

Apple’s **Voice Control** listens for the phrase. **Shortcuts** opens the launcher. It verifies Skydive’s signature, checks the Session menu, clicks **Start Voice** once if needed, then quits. You don’t need an API key or a separate wake word model.

**Wait for `Listening` before you speak.** The optional chime can play while Skydive is still connecting, or even if the launch fails. Click **Stop** when you’re done. Listening in the background counts toward your usage.

<a id="setup"></a>
## Bring Jarvis home

You’ll need **macOS 26 or later** and an account with access to Skydive. Sign in to ChatGPT for Mac and try starting voice mode in Skydive by hand first. If you can’t find it, check [OpenAI’s availability and setup guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac).

> **Try this in a private space.** Voice Control listens for the phrase. It doesn’t verify who said it, so a person nearby or even a video can trigger the command. With your permission, Skydive can see your screen and operate your Mac. Close sensitive windows and keep an eye on what it does. The phrase can’t wake a sleeping Mac or unlock it.

### 1. Build the launcher

Review the [build script](build.sh) and [Swift source](Sources/SkydiveVoice.swift). If you need Apple’s Command Line Tools, run `xcode-select --install` in Terminal and let the installation finish. Then run these commands in Terminal.

```sh
git clone https://github.com/zaneliglhf-hash/voice-wake-for-skydive.git
cd voice-wake-for-skydive
./build.sh
open .
```

Prefer a ZIP? Choose **Code → Download ZIP** on the [project page](https://github.com/zaneliglhf-hash/voice-wake-for-skydive), unzip it, and run `sh build.sh` in the extracted folder.

Open the new folder whose name starts with `build.` and drag **Jarvis for Skydive.app** into your Applications folder (`~/Applications`) before you grant permissions. Each build gets its own folder, so your previous build stays put.

### 2. Let it click the menu item

Go to **System Settings → Privacy & Security → Accessibility**. Click **+**, select the copy of **Jarvis for Skydive.app** you just moved, and enable it. Accessibility grants broad control. Only authorize a build you’ve reviewed and trust. Skydive asks for its own permissions, including microphone access.

Double-click the launcher to test it. **This requests a live voice session.** When you see `Listening`, click **Stop**. The launcher has no window of its own and quits after it finishes.

### 3. Create a shortcut

Open **Shortcuts**, make a shortcut named **Skydive**, and add the **Open App** action. Choose **Jarvis for Skydive**. Run the shortcut once, check that Skydive starts listening, then click **Stop**. Avoid pointing **Open File** at the hidden Skydive.app.

### 4. Pick a name

Go to **System Settings → Accessibility → Voice Control** and turn it on. Click **Commands**, choose your recognition language, and click **+**.

| Field | Choose |
| --- | --- |
| When I say | `Jarvis` |
| While using | Any Application |
| Perform | Run Shortcut → Skydive |

Click **Done**. Keep your Mac awake, unlocked, and online. Say **“Jarvis”**. You can skip the “Hey.” When you see `Listening`, give Skydive a task.

If you switch languages in Voice Control, add the command for each one. If “Jarvis” is hard to recognize, try a distinctive phrase like “Open the workshop.” [Apple’s guide to custom commands](https://support.apple.com/guide/mac-help/customize-voice-control-mchl9899c8a5/mac) has more tips.

<a id="sound"></a>
## Give it a little personality

Change **When I say** to rename your assistant. “Friday” is a fine choice until someone asks, “Are you free on Friday?”

For the soft hum, save [chime.wav](assets/chime.wav) somewhere you’ll leave it and arrange the shortcut actions in this order.

**Open App → Nothing → File (choose chime.wav) → Play Sound → Nothing**

You can also record your own “Right here” or use another sound you have permission to use. For a quiet shortcut, keep just **Open App**. The included file is an electronic chime with no movie dialogue.

<a id="help"></a>
## Is Jarvis taking the day off?

| What happened? | What to try |
| --- | --- |
| Nothing happens when I call. | Say “Show numbers” to check that Voice Control is listening. Check the input device, the selected language, and whether the command is enabled. |
| My Mac types everything I say. | Say “Command mode” to pause dictation while keeping voice commands available. |
| I hear the chime but the mic stays off. | Run the shortcut on its own. Check the [launcher status](SECURITY.en.md#status) and try starting voice mode manually in Skydive. |
| It keeps asking for permission after an update. | Remove only the launcher’s Accessibility entry and add the current build again. Leave the official apps’ permissions alone. |
| Saying “Jarvis” doesn’t unmute the session. | The launcher exits if voice mode is already active. Unmute in Skydive. |

## Roll credits

- Inspired by *Iron Man*. “Jarvis” is a command you can change. This independent project has no affiliation with or endorsement from Marvel, Disney, OpenAI, or Apple.
- The cover and diagram use original geometric artwork. The waveform comes from the included chime. No film stills, character art, or official logos appear here.
- The chime uses `forceField_002` and `forceField_004` from Kenney’s [Sci-Fi Sounds](https://opengameart.org/content/sci-fi-sounds), released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
