<p align="center">
  <img src="docs/gongfu.png" width="136" alt="Ink brush drawing of a gaiwan with a red sun">
</p>

<h1 align="center">Gongfu</h1>
<p align="center"><strong>Keep your Mac awake while you put the kettle on.</strong></p>
<p align="center">macOS 13+ · Apple silicon and Intel · MIT licence</p>
<p align="center"><a href="https://gongfu.bynyden.com">gongfu.bynyden.com</a> · <a href="https://ko-fi.com/bynyden">🍵 Buy me a tea on Ko-fi</a></p>

Gongfu puts a tiny **gaiwan**, a lidded Chinese tea bowl, in your Mac’s menu bar. Click it to keep a download, backup or render going while you step away. Click again to let your Mac sleep as usual.

Under the lid is Apple’s built-in `caffeinate` command. We told it this was a tea app. It took the news surprisingly well.

<p align="center">
  <img src="docs/gongfu-preview.png" width="460" alt="Gongfu’s tilted gaiwan above the right-click menu, showing 30 minutes remaining, timer options, battery protection and display settings.">
  <br>
  <em>Gongfu’s tilted gaiwan and right-click menu in v1.2.2.</em>
</p>

## Download and install

**[Download Gongfu v1.2.2 for Mac](https://github.com/devbynyden/gongfu/releases/download/v1.2.2/Gongfu-1.2.2-macOS-universal.zip)** · [Release notes and SHA-256 checksum](https://github.com/devbynyden/gongfu/releases/tag/v1.2.2)

1. Download **Gongfu-1.2.2-macOS-universal.zip** from the link above and double-click it to unzip.
2. Quit any older copy, then drag **Gongfu.app** into **Applications**.
3. Open Gongfu from **Applications**. If the gaiwan appears in your menu bar, you’re ready to brew. There’s no Dock icon.

### If macOS can’t verify Gongfu

Gongfu v1.2.2 is signed locally and hasn’t been notarized by Apple. Only continue if you trust the download and macOS says it can’t verify the developer or check the app for malicious software. **Stop if macOS reports malware, says the app is damaged or warns that it will harm your Mac.**

1. Dismiss the verification alert without moving Gongfu to the Trash.
2. Open **Apple menu → System Settings → Privacy & Security**.
3. Scroll down to **Security**. Find the message about Gongfu and click **Open Anyway**.
4. Authenticate if prompted, then confirm **Open**. Look for the gaiwan in your menu bar.

macOS remembers this exception for Gongfu. **Open Anyway** is available for about an hour after the first attempt. If you missed it, try opening Gongfu again. On a managed Mac, your IT team may restrict this option.

[Apple’s guide to opening downloaded apps safely](https://support.apple.com/en-us/102445) · [Build from source](#build-from-source)

## Your first brew

**Click** to fill the gaiwan. The lid tilts and a little steam escapes. Your Mac stays awake, and the screen can still turn off to save power. **Click again** to stop.

**Right-click** or **Control-click** for the tea menu. Pick **Keep Awake For → 1 Hour** and watch the tea disappear a quarter at a time.

<img src="docs/steep.png" width="720" alt="A one-hour timer shown as a full gaiwan at 60 minutes, three quarters at 45, half at 30, one quarter at 15, and empty when off.">

**Hover** to see how long you’ve been brewing or how much time is left. For a fresh reading, move away and hover again.

## The tea menu

| If you want to… | Choose… |
| --- | --- |
| Finish a big upload | **Keep Awake For** → 15 minutes, 30 minutes, 1 hour, 2 hours or 4 hours |
| Stay awake until the end of the workday | **Custom Timer** → `17:30` for the next 5:30 PM, local time |
| Give the build another 90 minutes | **Custom Timer** → `90`, `90m` or `1h 30m` |
| Pack up and leave without thinking about it | **Until Unplugged** while your laptop is on external power |
| Keep a recipe or presentation visible | Turn on **Keep Display Awake** |
| Save the last sip of battery | **Battery Protection** stops or blocks sessions at 20% or below on battery power. Pick another threshold or turn it off. |
| Have the gaiwan ready each morning | **Launch at Login** starts Gongfu with an empty bowl |

Find **Custom Timer** and **Until Unplugged** inside **Keep Awake For**. A new timer replaces the current session. Changing the display setting keeps your deadline. Custom durations run from one minute to seven days. If your tea has been steeping for seven days, please start over.

## Build from source

You’ll need a Mac with macOS 13 or later and Xcode or Apple’s Command Line Tools with Swift 6. Check with `swift --version`. If you need the tools, run `xcode-select --install` first.

```sh
git clone https://github.com/devbynyden/gongfu.git
cd gongfu
./build.sh
open build
```

Drag **Gongfu.app** from the build folder into **Applications**, then open it. Look in the menu bar for the gaiwan. Gongfu has no Dock icon. If you’re updating, quit the previous copy first.

The script builds for your Mac’s processor and signs the app locally. No package manager or developer account required.

## Under the lid

- Gongfu prevents **idle sleep**. Closing your laptop lid or choosing Sleep can still suspend work.
- Gongfu stops only its own `caffeinate` process. A session you started in Terminal can carry on steeping.
- Battery monitoring uses macOS power notifications. Timed sessions schedule the next tea level or expiry. There’s no clock ticking every second in the background.
- Preferences stay on your Mac. No accounts, analytics or network requests.

### Run the checks

From a logged-in macOS desktop, run `./build.sh test`. The test app briefly starts real `caffeinate` sessions and checks them with `pmset`. It also simulates unplugging and low battery, tests custom times and verifies the four tea levels. Your charger can stay exactly where it is.

Run `./package.sh` to build both architectures and verify the universal ZIP in `build/`. The script includes the licence in the app and writes a separate SHA-256 checksum.

## Licence

Gongfu is available under the [MIT licence](LICENSE). Share the tea. Keep the copyright notice.
