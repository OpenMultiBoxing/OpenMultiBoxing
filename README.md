![CI](https://github.com/OpenMultiBoxing/OpenMultiBoxing/workflows/CI/badge.svg)
# OpenMultiBoxing
<img src="https://OpenMultiBoxing.org/sshot7_0.png" alt="OMB 7.0 Screenshot" align="right">

Open source software for MultiBoxing any game or app. This is the continuation of [WowOpenBox](https://wowopenbox.org/).

Since version 2.0 you can also manage the windows of any Windows10 application or game (Eve online, Path of Exile, Browser Games, etc... under the "OpenMultiBoxing" moniker but this is the same code that started for just Wow and now works for both/all)

Web home: https://OpenMultiBoxing.org/

Github home: https://github.com/OpenMultiBoxing/OpenMultiBoxing#OpenMultiBoxing

The source for the [binary distribution](https://github.com/OpenMultiBoxing/OpenMultiBoxing/releases) (and the round robin wrapper) is built from https://github.com/OpenMultiBoxing/BuildKit (just mentioning that if you're curious, you don't need to look there to **use** OpenMultiBoxing)

## Main features

- **Dark mode** (v11.0.0+, needs its new .exe): Option menu > Appearance: same as Windows (the default, follows it when you change it), light or dark. See the [help](https://OpenMultiBoxing.org/help#appearance-dark-mode).
- Window Layout wizard and manual tweaking; get your game windows exactly how you want them to be to play.
   - **"2 big" (windows)** (v11.4.0+): two big windows side by side (e.g. tank and healer), the others smaller below them; on several monitors, the first 2 windows are the same size. The auto layouts also use the space a fixed aspect ratio leaves free (e.g. at 4:3 on a 16:9 monitor, 9 windows at the sizes 6 had).
   - **Fixed spots** (v11.5.0+): each window keeps its own spot and the main window gets an extra area: a swap sends the previous main window back to its spot. With the Mirrored layout, each spot always shows its own window, dimmed while it's the main one. See the [help](https://OpenMultiBoxing.org/help#window-layout-options).
   - Save different layouts as profiles (File > New Profile...) and cycle through them with the Ctrl-Shift-L (next) and Ctrl-Shift-Alt-L (previous) hotkeys. Pick which profiles are in the rotation with Profile > "Profiles in rotation..." (all but Default by default). Default is a profile too, with its own settings: saving another profile doesn't change it.
- Any game or app: pick it in the Game menu or add its window title with Game > "Add game window title..." (use `*` to match a changing part, e.g. a version number in the title).
- Instant swapping of windows; with keyboard hotkeys for fast switching to the next or any specific window.
   - Change any hotkey in File > "Hotkeys...": click it and press the new key combination (right click clears it, Undo goes back).
- Left and right mouse click broadcasting option (press W or both buttons or hold them for more than half a second (delay configurable in settings) to avoid broadcasting)
   - For applications that do not support mouse events through PostMessage, uncheck "Mouse broadcast: message mode" in the Options menu.
- **Key broadcasting** when turned on, with exclusions (e.g W A S D for movement from main window)
   - Skip some windows (e.g. 4 and 5) from key and mouse broadcasting: check "Skip" and pick them in its dropdown, toggle with Ctrl-Shift-E.
   - Broadcast delay: the other windows get the keys and mouse clicks a little later, each at its own random time, so they don't all act at the exact same moment. Set a hotkey for "Broadcast delay toggle" in File > "Hotkeys..." to turn it on and off (250 ms the first time; the time can be changed in the settings file, `broadcastDelay`). While it's on, the broadcast indicator shows ⏱.
   - **Rotate** (a.k.a. round robin): hold Right Shift and press a key several times (any key, even the ones not broadcast like A), e.g. to take turns with a stun: each press goes to the current window (as Right Shift + that key, which WoW treats as just the key) and, from the second press on, also to one other window, taking turns: the next window, then the one after, and so on; when it's the current window's turn again, that press only goes to it (with 5 windows: presses 1, 6, 11...). Each key has its own turn; swapping windows starts again. Click "Rotate Modifier" to pick another Shift, Ctrl or Alt key, right click to turn it off.
   - Rotate hotkeys (File > "Hotkeys...", 5 of them: hotkey, key to send, name) send their key to only one window per press, taking turns, even with broadcasting off. "Show the Rotate bar" there (or File > "Rotate bar") shows a button for each, with whose turn is next: click to send, right click to start the turns again. In the bar, click "⟳ Any key": until the mouse leaves it, every key you type goes to one window, taking turns. See the [help](https://OpenMultiBoxing.org/help#rotate).
   - Some applications/games do not accept PostMessage as a way to get input keys and you need to use OMB 5.2.7 with RoundRobin instead.
- **Key remap** you can change which key code is sent to the other windows.
- **Mirrors** (v10.0.0+): live, zoomable copies of an area of any game window (e.g. a bigger minimap, or the portraits of the small windows), anywhere on screen. File > "Mirrors...": "Add a mirror", click a window, drag the area; then drag to move, drag the sides to extend/shrink the area, mouse wheel to zoom, right click for options. Mirrors stay on their window as it gets swapped (or follow whichever window is main) and, outside of edit mode, act like that area of the window (v10.3.0+): mouse moves, all clicks and the mouse wheel go to the same place in it (right click option "Mouse goes to the source window", off for mirrors made with older versions: then mouse clicks go through the mirror). Mirrors can be see-through (right click > Opacity) and can focus their source window when clicked, or entered with focus follows mouse (right click option, off by default) (v11.1.0+). See the [help](https://OpenMultiBoxing.org/help#mirrors).
- **Mirrored layout**: "Mirrored" in Window Layout stacks all the game windows under the main one and shows the other positions as live mirrors of them: swaps are instant (no resizing), click a mirror to make that window main. Mouse broadcast works, and with Option menu "Mouse broadcast: track movement" the mouse moves too (e.g. tooltips show in the mirrors). Focus follows mouse only works for the main window; use a profile with a regular layout (and the profile hotkeys) when you need the real windows.
- **Multi-PC** broadcasting: Select "Listen for other OMB connections" in the options menu on the main computer. Select "Connect to..." in the File menu on the other computers, type the main computer's name. On the main computer, accept the connection request from the other computers (default port is 4464, can be changed in settings).
   - The main window shows the network status: number of connected remote PCs on the main one, "Pause input from ..." checkbox on the remotes.
   - On a remote PC with no captured window, keys go to the system and the mouse is scaled to the primary monitor (full screen). With one window, keys, clicks and mouse movement go to that window. With several, keys and clicks are repeated in each window (mouse movement is ignored).
   - You also have the Option to send mouse movements also to remote PCs.
- Secure text (password) broadcasting option (can also broadcast slash commands, etc)
- Many additional options to switch which window your keys are going to:
  - Swap windows with hotkeys.
  - Focus follow mouse: turns on/off the Windows&trade; accessibility feature so you just hover a window to make it receive keys (instantly: OMB sets the hover delay to 0 ms, below the 100 ms minimum of the Windows slider)
  - Focus next/previous/specific windows with hotkeys.
- Free, OpenSource and the Safest option available.
- Online [help](https://OpenMultiBoxing.org/help), menus and tooltips on most UI element to help discovering features.

Note: key broadcasting replaces the old round robin mode of OpenMultiBoxing (v6 and older; not the same as the new Rotate above). WowOpenBox has no broadcasting, per Blizzard's multiboxing changes. Use version 6 or below if you prefer the old round robin mode instead of broadcasting.

## Installation

OpenMultiBoxing is optimized for Microsoft Windows 10 or newer (works great with Windows 11).

Easiest: get it from the Microsoft Store, which installs and updates it for you (no Windows warning on first run):

<a href="https://apps.microsoft.com/detail/9n0dz59nl2dw"><img src="https://get.microsoft.com/images/en-us%20dark.svg" width="200" alt="Get it from Microsoft"/></a>

The Store version keeps its settings and profiles in `Documents\OpenMultiBoxing` (copy your `OpenMultiBoxingSettings*.tcl` files there to bring yours).
If it shows a "Bad Image" error about `tcl9twapi520.dll` when starting (Windows with Smart App Control turned on), update it to v11.5.2 or newer.

Or the zip: new since version 2.2 we made a compact all in one .exe binary distribution. Just grab the latest binary Zip file (e.g `OpenMultiBoxing-vX.Y.Z.zip`, not the source zip) and extract all to your desktop for instance. The binary (a single one that does broadcasting, without the old round robin mode) is built automatically by the Github CI and can be found on the [releases page](https://github.com/OpenMultiBoxing/OpenMultiBoxing/releases).
Binaries older than v11.5.2 left empty `TCL...` folders (some with `.dll` files) in your temporary files folder (type `%TEMP%` in the File Explorer address bar): you can delete them once OpenMultiBoxing is closed.

Go through the Window Layout Wizard to pick how many game windows you plan on playing with and their layout, save and apply.

Then start your game windows (e.g World of Warcraft) using battle.net launcher is fine/best (that way you don't need to keep typing your password). OMB since version 4.1 will automatically capture and place the windows in their respective position for you (you can turn that option off in the Option menu)

See the various `.bat` files for example of launching game windows automatically.

![OMB Window Layout GUI Screenshot](https://wowopenbox.org/sshotWindowLayout.png?src=github)

In dark mode (v11.0.0+, Option menu > Appearance):

![OMB dark mode Screenshot](https://openmultiboxing.org/sshot11_0.png?src=github)

Also checkout our [FAQ](https://github.com/OpenMultiBoxing/OpenMultiBoxing/wiki/FAQ)
