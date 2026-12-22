# Building PeekBar

## Arch package

```sh
cd packaging
makepkg -si
```

## By hand

Needs CMake, Ninja, Qt 6.7 or later, and Plasma 6 (`plasma-workspace`, `layer-shell-qt`, `kirigami`) to run.

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build
sudo cmake --install build
```

## Tests

`tests/test.sh` starts a private KWin on a virtual screen, with its own home folder and bus, and clicks through the bar. It never touches your desktop. Needs `kwrite`, `konsole`, `dolphin`, `spectacle`, `xdotool` and ImageMagick.

| Command | Covers |
| --- | --- |
| `tests/test.sh` | Hiding, switching, minimising, the menus, pinning |
| `tests/test.sh steps-options` | Always visible, closing windows, quitting |
| `tests/test.sh steps-many` | Thirty windows, and a full screen window |
| `tests/test.sh steps-screens` | Two monitors, and unplugging one |
| `tests/test.sh steps-drag` | Dragging something over the bar |
| `tests/test.sh steps-theme` | Following the colour scheme |
| `tests/test.sh steps-desktops` | Virtual desktops |
| `tests/test.sh steps-attention` | A window that wants attention |
| `tests/test.sh steps-empty` | Nothing pinned and nothing open |
| `tests/all.sh` | All of the above at once |
| `tests/test.sh shots-dark`, `shots-light` | The README screenshots |

Results and screenshots land in `tests/out-<name>/`.

## Source layout

- `src/Main.qml`: settings, the window list and one bar per monitor
- `src/Bar.qml`: the bar, the strip, hiding, and the window list menu
- `src/TaskButton.qml`: one program or window
- `src/shell.cpp`: menus and the mouse area, which QML can't do by itself

## Good to know

- The window list comes from Plasma's own `org.kde.taskmanager` QML module.
- Settings are in `~/.config/peekbar/peekbar.conf`.
- To stop it starting at login, copy `/etc/xdg/autostart/peekbar.desktop` to `~/.config/autostart/` and add the line `Hidden=true`.
