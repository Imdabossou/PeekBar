# AGENTS.md

Taskbar for KDE Plasma 6 on Wayland. QML with a little C++ (Qt 6).

## Commands

- Build: `cmake -B build -G Ninja && cmake --build build`
- Test: `tests/test.sh` (see [BUILDING.md](BUILDING.md) for the others)

## Conventions

- Branches: work on `development`; `main` only gets tested changes.
- Colours come from Kirigami. Only the strip is always white, with a dark rim so it shows on white windows.
- The version is in `CMakeLists.txt` and `packaging/PKGBUILD`.
- Keep README.md short. Build and technical detail goes in BUILDING.md.
- A `v*` tag makes CI build the package and draft a release. Test that package with `tests/all.sh <folder with peekbar and peekbar.desktop>`, then publish the draft.

## Traps

- KWin hides the window list from programs that don't ask for it. The `.desktop` file must list `org_kde_plasma_window_management` and have the real path of the program in `Exec`.
- The window is as wide as the screen and see-through. `Shell.setInputArea` is what lets clicks beside the bar reach the windows behind it.
- A layer-shell window stays on the monitor it is first shown on, so use `Shell.showOn`.
- A C++ object returned to QML without a parent belongs to the garbage collector. `Shell::screens` keeps ownership of the `QScreen`s, or they get deleted and the bar crashes.
- A change of `exclusionZone` only reaches KWin with the next frame.
- A window doesn't know its own position on Wayland. Menus are placed with Qt's `_q_waylandPopup*` properties.
- Never accept a drag over the bar, not even with `Qt.IgnoreAction`: KWin then reports a finished move and the sender deletes its data. `Shell::eventFilter` follows drags and refuses them.
- Use `Kirigami.Theme.focusColor` for the accent. `highlightColor` is nearly black on Breeze Dark.
- The strip must never be wider than the bar, or its ends reveal a bar that the mouse isn't on, and it hides again.
