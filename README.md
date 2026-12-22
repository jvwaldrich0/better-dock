<div align="center">

<img src="docs/banner.svg" alt="Better Dock: your apps, one zoom away, on KDE Plasma" width="100%">

![KDE Plasma 6](https://img.shields.io/badge/KDE_Plasma-6-1D99F3?logo=kde&logoColor=white)
![Wayland and X11](https://img.shields.io/badge/session-Wayland_%26_X11-3DAEE9)
![Qt 6](https://img.shields.io/badge/Qt-6-41CD52?logo=qt&logoColor=white)
[![GPL-3.0-or-later license](https://img.shields.io/badge/license-GPL--3.0--or--later-green)](LICENSE)

**A dock for KDE Plasma that swells around your apps as the pointer passes,<br>holds your widgets and gets out of the way when a window needs the space.**

<sub>Based on <a href="https://invent.kde.org/plasma/latte-dock">Latte Dock</a>, by Michail Vourlakos and contributors, and on its <a href="https://github.com/CaptSilver/latte-dock-qt6">Plasma 6 port</a>, by David Goree.</sub>

[Install](#install) · [Using it](#using-it) · [Make it yours](#make-it-yours) · [Coming from Latte Dock](#coming-from-latte-dock) · [Credits](#credits)

<a href="docs/demo.mp4"><img src="docs/demo.webp" alt="The pointer slides along the dock: the icons grow and the black background swells around them. In the edit window, the dock changes from Island to Notch and back and gets thicker, and then it swells again" width="820"></a>

<sub>Recorded on X11. Click it for the video.</sub>

</div>

## Why

Latte Dock was the dock many people used on Plasma, and its development stopped. A port brought it to Plasma 6, but only for Wayland. Better Dock picks it up from there.

- **Zoom that follows the pointer.** Icons grow and shrink smoothly around it, by as much as you like, and never jump.
- **Notch and Island.** A dock that grows out of the screen edge, or one that floats as a pill, made to match Dynamic Island.
- **A background that moves with the zoom.** The Notch and the Island swell around the icons that grow, in one smooth curve.
- **Wayland and X11.** The same build runs on both. Plasma itself supports X11 up to version 6.7.
- **Apps and widgets together.** Any Plasma widget can sit next to your apps.
- **Out of your way.** Always visible, hidden until you need it, or dodging only the windows that touch it.
- **On any edge.** One dock or several, at the bottom, top, left or right, as a dock or as a full panel.

<div align="center">
<img src="docs/island.webp" alt="Island: the dock floats as a black pill that swells around the zoomed icons" width="49%">
<img src="docs/notch.webp" alt="Notch: the dock is joined to the bottom edge by two small curves and swells around the zoomed icons" width="49%">
<img src="docs/thick.webp" alt="Island at 160% thickness: more room around the icons and a taller curve" width="49%">
<img src="docs/translucent.webp" alt="Island with a translucent background: the wallpaper shows through the dock and its curve" width="49%">
<br><sub>Island, Notch, a thicker Island and a translucent one</sub>
</div>

## What this adds to the port

| | |
|---|---|
| **X11** | Zoom, auto-hide, dodging, blur and reserved space work on X11 again. |
| **Editing on Wayland** | The grid of the edit mode sits behind the dock instead of covering its icons, and the button to rearrange widgets can be turned off again. |
| **Blur in the right place** | On X11, the blur sits behind the dock instead of floating above it. |
| **A dock that always comes back** | Some icon sizes, such as 58 px, could leave the dock hidden after a restart. |
| **A new zoom** | Every icon follows the pointer as a spring: it starts softly, keeps its speed when you change direction and is the same at any refresh rate. |
| **Notch and Island** | Two backgrounds next to the one of the Plasma theme, with eight colors or your own, on any edge of the screen. |
| **A background that follows the zoom** | The Notch and the Island swell around the icons that grow, by as much as you like. The blur follows the curve. |
| **A thicker dock** | The background goes up to 200% thickness in the three styles, with the icons still in the middle. |
| **A new edit window** | Dark, with the pages on the side, the backgrounds drawn so you see what you pick, and pages that scroll to their last option. |
| **Task options that work** | On Plasma 6, the Tasks page and the lists of the edit window didn't respond. |
| **Its own identity** | Its own name, icon and settings, so it doesn't touch the ones from Latte Dock. |

## Install

There are no packages yet, so you build it from source.

### Requirements

- **KDE Plasma 6.4** or newer, on Wayland or X11. It uses KWin and Plasma services, so it won't work on other desktops.
- Qt 6.7 and KDE Frameworks 6.8, or newer.

On Arch and its derivatives:

```sh
sudo pacman -S --needed base-devel git cmake ninja extra-cmake-modules plasma-desktop plasma-workspace \
    libplasma layer-shell-qt kwayland plasma-wayland-protocols plasma-activities-stats libksysguard knewstuff
```

<details>
<summary><b>On other distributions</b></summary>

Install the development packages for:

- **CMake** 3.16 or newer and **extra-cmake-modules** 6.8 or newer
- **Qt 6:** DBus, Gui, Qml, Quick, Widgets, WaylandClient, and Test for the tests
- **KDE Frameworks 6:** Archive, Config, CoreAddons, Crash, DBusAddons, GlobalAccel, GuiAddons, I18n, IconThemes, KIO, Kirigami, NewStuff, Notifications, Package, Service, Svg, WidgetsAddons, WindowSystem, XmlGui
- **Plasma 6:** libplasma, PlasmaActivities, PlasmaActivitiesStats, KSysGuard, LibNotificationManager
- **Wayland:** KWayland, LayerShellQt, PlasmaWaylandProtocols 1.6 or newer
- **X11, optional:** xcb, xcb-randr and xcb-shape. They are found automatically; `-DLATTE_X11=OFF` builds without them.

On Fedora, look for the `kf6-*-devel`, `plasma-*-devel`, `libplasma-devel` and `layer-shell-qt-devel` packages.

</details>

### Build and install

```sh
git clone https://github.com/jvwaldrich0/better-dock.git
cd better-dock
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr \
    -DKDE_INSTALL_USE_QT_SYS_PATHS=ON -DBUILD_TESTING=OFF
cmake --build build
sudo cmake --install build
```

Then open **Better Dock** from the app menu. To start it at login, right-click the dock, choose **Configure Better Dock…** and turn on **Enable autostart during startup** under Preferences.

**Update:** run `git pull && cmake --build build && sudo cmake --install build`, then restart the dock.

**Remove:** turn off the autostart, quit the dock from its menu and run `sudo xargs rm < build/install_manifest.txt`.

> [!NOTE]
> Keep `-DKDE_INSTALL_USE_QT_SYS_PATHS=ON`. Without it Plasma doesn't find the dock's parts, and the dock won't load.

## Using it

| Do this | What happens |
|---|---|
| Click an app | Opens it, minimizes it or brings it back; with several windows, shows them side by side |
| Middle-click an app | Opens a new window of it |
| Scroll on an app | Goes through its windows |
| Drag an app | Changes its place |
| Press <kbd>Meta</kbd>+<kbd>1</kbd> to <kbd>9</kbd> | Opens or switches to the app in that position |
| Press <kbd>Meta</kbd>+<kbd>Ctrl</kbd>+<kbd>1</kbd> to <kbd>9</kbd> | Opens a new window of the app in that position |
| Press <kbd>Meta</kbd>+<kbd>A</kbd> | Opens the edit window |
| Press <kbd>Meta</kbd>+<kbd>`</kbd> | Shows the dock when it is hidden |
| Right-click an empty part of the dock | Opens the menu: edit the dock, add widgets, add another dock or panel, switch layouts |

Plasma's own panel may already use <kbd>Meta</kbd>+<kbd>1</kbd> to <kbd>9</kbd>. You can change the shortcuts in System Settings → Shortcuts → Better Dock.

## Make it yours

Right-click the dock and choose **Edit Dock…**. Changes show on the dock as you make them.

<div align="center">
<img src="docs/edit.webp" alt="Edit window over the dock, on the Appearance page, with the three backgrounds, their colors and the size of the icons" width="49%">
<img src="docs/edit-background.webp" alt="The end of the Appearance page, with Thickness at 165%, Follow zoom at 100% and Opacity, and the thicker dock below" width="49%">
</div>

| | What you can change |
|---|---|
| **Place** | The edge of the screen, the alignment, and which screen it follows. |
| **Visibility** | Always visible, auto hide, dodge the active window, dodge maximized windows, windows go below, or a sidebar on demand, with its own delays. |
| **Size** | Icon size, zoom, length, and the distance from the edge of the screen. |
| **Look** | Plasma theme, Notch or Island, and its color; background thickness, how much it follows the zoom, opacity, blur, rounded corners, shadows and colors that follow the window underneath. |
| **Tasks** | What each mouse button does, window previews, grouping and badges. |
| **Indicators** | The mark under open apps: Better Dock's own, Plasma's, or a tab style. |
| **Layouts** | Save complete sets of docks and panels, switch between them, or give each Plasma activity its own. |

<div align="center">
<img src="docs/left.webp" alt="The dock as a Notch on the left edge of the screen, zooming vertically" width="49%">
<img src="docs/menu.webp" alt="The dock's menu" width="49%">
<img src="docs/layouts.webp" alt="Settings window with the list of layouts" width="70%">
</div>

To change the background, open **Appearance** and pick one under **Style**. Going back to the Plasma theme brings back the size, corners and distance it had.

Two sliders under **Background** shape the dock:

- **Follow zoom**, for the Notch and the Island, sets how far the background rises around the zoomed icons, from 0% (it stays flat) to 200%.
- **Thickness** goes up to 200%. Above 100%, the dock grows around the icons, which keep their size.

Turn on **Advanced** at the bottom of the edit window to see every option.

## Coming from Latte Dock

The first time it opens, Better Dock copies your Latte Dock settings, layouts and templates. The originals stay where they are, so you can go back at any time.

- **Quit Latte Dock first,** and turn off its autostart. Both can be installed, but two docks would compete for the same edge and shortcuts.
- **Layouts and backups** exported from Latte Dock (`.layout.latte`, `.view.latte` and `.latterc`) can be imported.
- **Indicators made for Latte Dock** don't work yet: they load its modules by name, and here those have another name.

To copy the settings again, quit Better Dock, remove `~/.config/betterdockrc` and `~/.config/betterdock`, and open it.

## Status

Better Dock is young. It was tested on Plasma 6.7, on X11 and on Wayland: zoom, blur, edit window, auto-hide, dodging, reserved space and grouped windows. The Wayland tests ran in a nested session with one screen, so window previews, several screens and fractional scaling still need a look there. When the pointer moves very fast, the edge of an icon can slip past the curve for a moment. Please [open an issue](https://github.com/jvwaldrich0/better-dock/issues) if something is off.

## Contributing

Bug reports, ideas and pull requests are welcome. To run the tests, build without `-DBUILD_TESTING=OFF` and install it, because the QML tests load the installed modules:

```sh
ctest --test-dir build --output-on-failure
```

## Credits

- [Michail Vourlakos](https://github.com/psifidotos) created Latte Dock and wrote most of the code this project stands on.
- [Smith AR](https://github.com/audoban) worked on the original Latte Dock.
- [David Goree](https://github.com/CaptSilver) ported it to Qt 6 and Plasma 6.
- [João V. Waldrich](https://github.com/jvwaldrich0) created and maintains Better Dock.

The full list is in [AUTHORS.md](AUTHORS.md), and the git history keeps every original commit.

## License

Better Dock is distributed under the [GPL-3.0-or-later](LICENSE). The code that comes from Latte Dock keeps its authors' notices and its own license, GPL-2.0-or-later for most of it, which allows this. Each file, or `.reuse/dep5`, states its license, and the texts are in [LICENSES](LICENSES). Not affiliated with KDE or endorsed by Latte Dock's authors.
