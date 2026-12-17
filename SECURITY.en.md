<p align="center"><a href="SECURITY.md">简体中文</a> &nbsp; | &nbsp; <strong>English</strong></p>

# Before you turn on the mic

[Back to setup](README.en.md#setup) · [Check the launcher status](#status) · [Uninstall](#remove)

| Component | What it does |
| --- | --- |
| macOS Voice Control | Uses the microphone to recognize commands. It can also dictate into text fields. Nearby voices and audio from speakers can trigger it. |
| Shortcuts | Opens the launcher and optionally plays a local file. Check the actions in your shortcut before running it. |
| Jarvis for Skydive | Uses Accessibility permission to check which apps are running, open or activate the app as needed, and interact with Skydive’s Session menu. It runs only when called. |
| ChatGPT and Skydive | Handle the voice session, network connection, and task. With your permission, Skydive can see your screen and operate other apps. Read [OpenAI’s guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) before you start. |

## What you’re granting

- The [build script](build.sh) compiles the launcher locally and verifies its ad hoc signature. That check only verifies the local build’s integrity. Apple hasn’t notarized it. The script doesn’t install apps, request administrator privileges, download code, or add login items. Keep macOS security checks enabled.
- The [launcher](Sources/SkydiveVoice.swift) checks the bundle identifier and developer team signature before opening an app. It verifies the running Skydive process before reading the menu and again before clicking **Start Voice**. Accessibility permission itself extends beyond Skydive. Review changes before authorizing another build.
- The launcher doesn’t record audio, capture the screen, read conversations, send global keystrokes, or make network requests. It stores the time, result, and duration of the latest run in local preferences. macOS and the official apps may keep their own logs.
- This tool relies on the app’s location, signature, menu labels, and Accessibility interface. Updates or a different interface language can break it. If something looks wrong, stop and check the official app. Keep signature verification in place.
- The chime can play even if the connection fails. Watch what Skydive does, especially when it sends a message, shares files, or changes important data. Click **Stop** to end the task. Pause Voice Control and lock your Mac before stepping away.

<a id="status"></a>
## Check the last run

This read-only command won’t start a voice session. If you haven’t run the launcher yet, there may be no result to show.

```sh
defaults read local.jarvis.SkydiveVoiceLauncher lastResult
```

| Result | What it means |
| --- | --- |
| `accessibility-required` | Allow the launcher under **Privacy & Security → Accessibility**, then run it again. |
| `chatgpt-missing` or `skydive-not-running` | Open Skydive from ChatGPT for Mac and check your account’s access. |
| `app-signature-or-path-error` or `unverified-skydive` | A path or signature check failed. Verify the app’s source and version before trying again. |
| `voice-mode-requested` | The launcher requested voice mode. Wait for `Listening`. |
| `already-in-voice-mode` | Voice mode was already active. The launcher left it alone. |
| `start-voice-unavailable`, `target-closed`, or `voice-request-error-…` | Check that Skydive is still running and that the Session menu shows a supported command in English or Chinese. |

<a id="remove"></a>
## Uninstall

1. Click **Stop** in Skydive. In Voice Control, remove the command for each language you set up. Leave Voice Control on if you use it for other things.
2. Delete the shortcut you created. Remove **Jarvis for Skydive** from **System Settings → Privacy & Security → Accessibility**.
3. Move the launcher, its build folders, and any unwanted chime files to the Trash. Keep ChatGPT and Skydive installed.
4. To clear the launcher’s local preferences, wait for it to quit and run `defaults delete local.jarvis.SkydiveVoiceLauncher`.

## Report a problem

For routine troubleshooting, share only your major macOS version, the menu language, and the relevant status above. Keep recordings, screenshots, full logs, account details, device identifiers, and file paths private.

For a security issue, [report a vulnerability privately](https://github.com/zaneliglhf-hash/voice-wake-for-skydive/security/advisories/new). Don’t include sensitive information in a public issue.
