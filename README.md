<p align="center">
  <img src="docs/icon.svg" width="128" height="128" alt="Witch's hat icon with a W floating in the gap above the brim">
</p>

# Witti

**English** · [日本語](README.ja.md)

Witti is a menu bar app for macOS 13 and later. It brings together a middle click with a three-finger tap, automatic app quitting when the last window closes, window tiling, moving windows between displays, and screenshots.

<a name="操作"></a>

## Controls

- Use the witch's hat icon in the menu bar to toggle three-finger taps and automatic quitting independently.
- Under **Apps not to quit automatically** (「自動終了しないアプリ」), check running apps to exclude them. Uncheck an app to include it again. Your settings persist after restarting.
- Finder and Witti itself are always excluded from automatic quitting, as are background apps that do not appear in the Dock.
- ⌘Q works as usual in each app. You can still quit excluded apps manually.
- When the last regular window closes, for example by clicking the red close button or pressing ⌘W, Witti requests a normal quit about 0.65 seconds later. Each app handles save prompts and canceled quit requests itself. Witti never force-quits apps.
- Witti does not quit an app automatically if windows remain open, the app is hidden, or its window list cannot be obtained. Apps that use custom windows or hide rather than close their windows may not quit automatically.
- Automatic quitting may interrupt background work. Exclude apps that should continue handling notifications, playing music, recording, syncing, or performing other background tasks.

<a name="スクリーンショット"></a>

## Screenshots

Press **⌃⌥S (Control + Option + S)** to open the capture menu near the pointer. Release the keys before selecting an option.

- **Select region** (「範囲選択」): drag over the area to capture.
- **Full screen** (「画面全体」): capture the display that contained the pointer when you opened the menu.

The image is copied to the clipboard and can be pasted with ⌘V. It is not saved to a file. Press Esc to cancel. Before using this feature for the first time, grant Witti screen recording permission in **System Settings → Privacy & Security** and restart if macOS asks you to.

⌘⇧S remains available for actions such as Save As. You can turn off Witti's capture shortcut through the witch's hat icon → **Screenshot** (「スクリーンショット」) → **Open with ⌃⌥S** (「⌃⌥S で開く」) to restore the key's previous behavior. The same menu still lets you capture via **Choose capture method…** (「撮影方法を選ぶ…」).

<a name="フォルダ構成"></a>

## Project structure

| Path | Contents |
| --- | --- |
| `src/main.m` | App startup, menu bar, and feature initialization |
| `src/trackpad/` | Three-finger tap detection |
| `src/autoquit/` | Window monitoring and automatic quitting |
| `src/windows/` | Window tiling, moving between displays, and layout calculations |
| `src/screenshot/` | Screenshots and copying to the clipboard |
| `resources/` | App configuration (Info.plist) |
| `tools/` | Icon generation tools |
| `tests/` | Automated tests and test apps |
| `docs/` | Images shared by the README and app icon |
| `build/` | Generated app and test executables (not tracked in Git) |

<a name="ビルド"></a>

## Build

On a Mac with Xcode Command Line Tools installed, run:

```sh
git clone https://github.com/unhurriedhelix129/Witti.git
cd Witti
sh build.sh
```

Move the generated `build/Witti.app` to `~/Applications` using Finder, then open it. Witti registers itself as a login item on its first launch. To disable this, turn off **Launch at login** (「ログイン時に起動」) in the witch's hat menu.

Grant Witti permission under **System Settings → Privacy & Security → Accessibility**. If you use the default ad-hoc signature, macOS may require you to grant permission again after an update. Tap detection uses the private MultitouchSupport framework and may stop working after future macOS changes.

To use the same certificate when updating, save the SHA-1 fingerprint (40 hexadecimal digits) of a code signing certificate in your Keychain on a single line in `~/Library/Application Support/Witti/signing-identity`, then run `sh build.sh`. The build stops if it cannot sign with the specified certificate. If you change the signing identity, reconfigure permissions such as Accessibility.

<a name="テスト"></a>

## Tests

The build tests tap detection, automatic quitting exclusions, window layout, menus, and screenshot operations. `sh tests/run.sh` launches a test app, minimizes one of its two windows, and checks that the app quits only after the last remaining window closes. The process running the tests needs Accessibility permission. Stop other automatic quitting utilities when running the tests in isolation. `sh tests/run.sh --installed` checks quitting with the running instance of Witti.

<a name="画面分割"></a>

## Window tiling

Use **Window tiling** (「画面分割」) in the witch's hat menu to arrange the frontmost window. Dragging and keyboard shortcuts can be disabled independently in this menu.

| Key to press with Control + Option | Layout |
| --- | --- |
| ← → ↑ ↓ | Left, right, top, or bottom half |
| U / I | Top left / top right |
| J / K | Bottom left / bottom right |
| Return | Maximize within the area excluding the menu bar and Dock |
| Delete (⌫) | Restore the position and size from before the first tiling action |

Drag a window by its title bar to an edge or corner of the screen, then release it when a preview appears. Move away from the edge to cancel. With multiple displays, dragging uses the destination display; keyboard shortcuts use the display that contains the largest portion of the window. Full-screen windows and fixed-size windows are excluded. An app's minimum window size may cause it to exceed the requested area.

`clang -Wall -fobjc-arc -framework Cocoa -framework Carbon tests/TileFixture.m -o build/tileFixture && build/tileFixture` tests the window arrangement shortcuts in the running instance of Witti. The process running the test needs Accessibility permission. A dedicated test window is temporarily brought to the front during the test.

Window tiling and moving between displays also work with Moove's borderless player. Depending on how many videos are shown at once, minimum-size constraints may prevent the player from fitting in half or a quarter of the screen.

<a name="ディスプレイ間の移動"></a>

### Moving between displays

Press Control + Option + → with a window at the right edge to move it to the left half of the display on the right. Press Control + Option + ← at the left edge to move in the opposite direction. With two vertically stacked displays, a window at either edge can move to the other display. Corner-tiled windows retain their vertical position when moving. A full-width window is placed in half of its current display on the first action. This repeated shortcut behavior does not apply when arranging windows through the menu or by dragging.

Press Control + Option + Shift + an arrow key to move the frontmost window to another display in that direction. Use ↑ and ↓ for vertically arranged displays and ← and → for horizontally arranged displays. If there is no display in the specified direction, the window does not move. You can also select a display by its name via the witch's hat icon → **Window tiling** (「画面分割」) → **Move to display** (「ディスプレイへ移動」).

Half-screen, quarter-screen, and maximized layouts are recalculated for the destination display's usable area. Regular windows retain their original size and relative position as closely as possible. Press Control + Option + Delete (⌫) to restore the original position and size from before the first arrangement.

To test moving back and forth between two displays, build the test executable above and run `build/tileFixture --displays`.

Use `build/tileFixture --edges` to test moving between two displays from their left and right edges.
