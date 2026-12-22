# Better Dock

A dock for KDE Plasma with parabolic zoom, created and maintained by [João V. Waldrich](https://github.com/jvwaldrich0).

Better Dock is based on [Latte Dock](https://invent.kde.org/plasma/latte-dock), by Michail Vourlakos and contributors, and on its [Plasma 6 port](https://github.com/CaptSilver/latte-dock-qt6), by David Goree. It is an independent project: neither Latte Dock's authors nor KDE maintain or endorse it. See [AUTHORS.md](AUTHORS.md) for the full credits.

> **Early days.** The code is still very close to the Plasma 6 port, and the program, its packages and its settings still use the `latte-dock` name. Don't install it next to Latte Dock yet: they would overwrite each other.

What is different so far
===========

- **X11 sessions work again**, next to Wayland. Plasma itself supports X11 up to 6.7.
- **The blur sits behind the dock on X11**, instead of floating above it.

Installation
============

There aren't any packages yet, so you'll build it yourself.

### What you need

A Plasma 6 desktop plus the Qt 6 / KF6 development stack:

- **CMake >= 3.16** and **extra-cmake-modules (ECM) >= 6.5**
- **Qt >= 6.6** — DBus, Gui, Qml, Quick, Widgets, WaylandClient
- **KDE Frameworks >= 6.5** — Archive, Config, CoreAddons, Crash, DBusAddons, GlobalAccel, GuiAddons, I18n, IconThemes, KIO, KirigamiPlatform, NewStuff, Notifications, Package, Service, Svg, WidgetsAddons, WindowSystem, XmlGui
- **Plasma 6** — libplasma (Plasma), PlasmaQuick, PlasmaActivities, PlasmaActivitiesStats
- **KSysGuard** and **LibNotificationManager**
- **Wayland** — KWayland, LayerShellQt, PlasmaWaylandProtocols >= 1.6, Wayland (Client), qtwaylandscanner
- **XCB** (xcb, xcb-randr, xcb-shape) — optional, for running in an X11 session; found automatically, turn it off with `-DLATTE_X11=OFF`
- **Qt Test** — only for a test build (on by default; see below)
- **Qt QuickTest** — only for a test build against a libplasma older than 6.5 (see [Running the tests](#running-the-tests))

Grab the matching `-dev` / `-devel` packages for those. If you're already on a Plasma 6 desktop you probably have most of them; the ones people tend to forget are `extra-cmake-modules`, `layer-shell-qt`, the libplasma dev package and `plasma-wayland-protocols`. On Arch they're in `extra` (`plasma-desktop`, `layer-shell-qt`, `extra-cmake-modules`); on Fedora look for the `kf6-*-devel`, `plasma-*-devel`, `libplasma-devel` and `layer-shell-qt-devel` packages.

### Building it

```
git clone https://github.com/jvwaldrich0/better-dock.git
cd better-dock
cmake -B build -DCMAKE_INSTALL_PREFIX=/usr -DKDE_INSTALL_USE_QT_SYS_PATHS=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build -j$(nproc)
sudo cmake --install build
```

Don't drop `-DKDE_INSTALL_USE_QT_SYS_PATHS=ON` — it lands the QML packages where Plasma actually looks for them. Without it the dock and its widgets won't load.

The tests are built by default. If you only want the dock, add `-DBUILD_TESTING=OFF` and skip the Qt Test and QuickTest packages above.

### Running the tests

`ctest --test-dir build` runs the suite. The QML tests need `org.kde.plasma.plasmoid` and `org.kde.plasma.configuration` as importable QML modules, which libplasma ships from 6.5 on. Against an older libplasma (openSUSE Leap 16.0 has 6.4.2) the test build also compiles a `qmltestrunner` replacement that makes libplasma register those types itself, and that needs the Qt 6 QuickTest development package (`qt6-quicktest-devel` on openSUSE, `qt6-qtdeclarative-devel` on Fedora, `qt6-declarative-dev` on Debian and Ubuntu). Configure stops with a message if it is missing. On libplasma 6.5 and newer nothing extra is built. The `coveragepytests` entry tests the coverage scripts and needs pytest for the system `python3` (`python3-pytest` on Fedora, Debian and Ubuntu); without it that entry fails.

## Running it

```
latte-dock
```

or open **Latte Dock** from the applications menu. The name will change along with the rest of the project.

License
============

GPL-2.0-or-later, as in Latte Dock; the text is in [LICENSE](LICENSE). A few files use other compatible licenses, stated at the top of each one or in `.reuse/dep5`, with the texts in [LICENSES](LICENSES).
