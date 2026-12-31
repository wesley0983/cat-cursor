# Cat Cursor

> **原作者 / Original project:** [brocketdesign/cat-cursor](https://github.com/brocketdesign/cat-cursor)
>
> 這是個人修改的 fork，原始程式、角色與音效皆出自原作者。目前的修改：Mac 版開關快捷鍵改為 Control-Option-M；滑鼠停下 2 秒就坐下、4 秒就開始玩玩具；新增「起來走走」提醒（預設關閉）；尾巴擺動更生動（可切換回原本的尾巴）。下方的下載連結是原作者的版本，快捷鍵仍是 Control-Option-Command-C。
>
> This is a personal fork. The app, characters and sounds are by the original author. Changed here, on Mac only: the on/off shortcut is Control-Option-M, the cat sits after 2 seconds and plays after 4, there is an optional break reminder (off by default), and the tail is livelier (you can switch back to the original). The downloads below are the original builds, which still use Control-Option-Command-C.

Your mouse pointer, replaced by a little cat that runs after your mouse. Or a fox. Or a bunny.

![Characters running and talking](docs/demo.gif)

**[Download for Mac](https://github.com/brocketdesign/cat-cursor/releases/latest/download/Cat-Cursor.zip)** · macOS 14 or later, Apple Silicon and Intel

**[Download for Windows](https://github.com/brocketdesign/cat-cursor/releases/latest/download/Cat-Cursor-Windows.zip)** · Windows 10 or 11, new and a little less tested

[Watch the video](https://github.com/brocketdesign/cat-cursor/releases/latest/download/cat-cursor-square.mp4)

## Install on a Mac

1. Download and open the zip, then drag **Cat Cursor** to your Applications folder.
2. Open it. macOS blocks it the first time, because the app isn't registered with Apple (that needs a paid developer account).
3. Go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**. You only do this once.

## Install on Windows

1. Download the zip, right-click it and choose **Extract All**.
2. Open **Cat Cursor.exe**. Windows shows a blue warning, because the app isn't signed (that needs a paid certificate). Click **More info > Run anyway**.

There is nothing else to install. The cat's icon sits next to the clock, and Control-Alt-Shift-C turns it on or off. To remove the app, quit it from that icon and delete the file.

## Turning it off

The app asks for no permissions and never goes online. On a Mac, to turn the cat off, press Control-Option-M or use its menu bar icon. Quitting brings your normal arrow back.

## What it does

![Every reaction](docs/reactions.png)

Clicks, scrolling, purring and dizzy falls have soft sound effects, and each animal has its own voice. Turn them on or off in the app's icon menu, or set the volume in the **Cursor** tab.

It also has a ball of yarn you can throw around the screen (in the same menu).

## Toys

![Batting yarn, stalking a wind-up mouse, swatting a feather, hugging a plush fish](docs/toys.png)

Leave the mouse alone for a few seconds and your cat starts to play. Pick its toy in the **Cursor** tab: a ball of yarn, a wind-up mouse, a feather, a plush fish, a surprise, or nothing.

## Break reminder (this fork, Mac only)

Turn it on in the last tab of the settings, the clock with cat ears. After 50 minutes at the computer (or 20 to 120, your choice), the cat walks to a bottom corner, meows, stretches and asks you to move. It asks once, then waits until you have been away from the mouse and keyboard for 5 minutes, and welcomes you back. **Show me** plays it right away, and the menu bar icon can silence it for today.

## Lively tail (this fork, Mac only)

The whole tail moves now, not just the tip: a soft S while walking, a happy quiver while purring, quick lashes while playing, slow sweeps while sitting and a twitch in its sleep. **Lively tail**, in the menu bar icon's menu and under the preview in the settings, switches between this and the original tail.

## 12 characters

![The built-in characters](docs/characters.png)

## 6 superheroes (Mac only for now)

![Voltpaw, Emberfox, Frostbun, Bouldor, Duskclaw and Novahound](docs/heroes.png)

Move fast or click to see their powers: lightning, fire, ice, earthquakes, shadow smoke and stars. They're at the end of the **Styles** row. You can also give a cape, a hero suit or a power to your own characters.

[Watch them in action](https://www.youtube.com/shorts/15-0VEQwVsY)

## Your language

![The language picker, where every language has its own meow](docs/languages.png)

English, 简体中文, Français, 日本語 and Español. The app follows your computer, and the speech bubble at the top of its window changes it.

Yours isn't there? Click the speech bubble, then **Create a language…**. You get a small text file to translate, and **Add a language…** puts it in the app right away. To share it with everyone, see [how to translate](Languages/README.md).

## Make your own

Change the colours, pattern, eyes, ears, tail and accessories, use any emoji or your own picture, or press **Surprise me**. The app's icons change to match.

The settings come in two designs, red yarn and golden cat parts. Switch between them at the top of the window.

![The settings in both designs](docs/make-your-own.png)

## Build it yourself

`./build.sh` builds the app, zips it and installs it in `~/Applications`. It needs Xcode's command line tools and nothing else.

| File | What's in it |
|---|---|
| `Pose.swift` | The moves |
| `Tail.swift` | The lively tail |
| `Rig.swift` | The bones |
| `Renderer.swift` | The GPU drawing |
| `Follower.swift` | Reactions to the mouse |
| `Style.swift` | The built-in characters |
| `Powers.swift` | The superheroes' powers |
| `Breaks.swift` | The break reminder |
| `Toys.swift` | The toys, and how they are played with |
| `Play.swift` | The two designs of the settings, and the Mac menu |
| `Lang.swift` | Languages, with one file each in `Languages/` |

The Windows version is in `windows/` (C#, no extra packages). `dotnet build windows` makes it on a Windows PC, and GitHub builds and tests every change.

On a Mac, your own styles are saved in `~/Library/Application Support/Cat Cursor/styles.json`. `CATCURSOR_DIR=$(mktemp -d) "build/Cat Cursor.app/Contents/MacOS/CatCursor" --logictest` runs the checks without moving your pointer. `promo/` draws the video and pictures, and `promo/sound.py` makes every sound and the music.

Inspired by the "Cat cursor" concept by [bitan paul (@bitan_builds)](https://x.com/bitan_builds/status/2136065279038029899). All code and drawings here were made from scratch.
