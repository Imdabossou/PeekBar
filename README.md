# <img src="docs/icon.png" width="36" align="top" alt=""> PeekBar

A taskbar for KDE Plasma that stays out of the way. Move the mouse to the bottom edge and it slides up; move away and only a small white strip is left.

Made for people who miss the Cairo Shell taskbar from Windows. No accounts, no internet access.

<p>
  <img src="docs/screenshots/dark.png" width="766" alt="The bar with two windows and a pinned folder, dark theme">
</p>
<p>
  <img src="docs/screenshots/hidden.png" width="380" alt="Hidden, with only the white strip showing">
  <img src="docs/screenshots/light.png" width="380" alt="The window list open, light theme">
</p>

## Features

- **Switch windows** with a click. Click the active one to minimise it, middle-click for a new window
- **Pin programs** so they're always there. Your file manager is pinned to begin with
- **Window list** with full titles, behind the ≡ button
- **Out of the way** of full screen games and videos
- **Every monitor** gets its own bar
- **Follows your Plasma colours**, light or dark
- **Can stay visible** if you prefer, and windows then make room for it

## Download

Get the `.pkg.tar.zst` file from [Releases](../../releases) and run `sudo pacman -U` followed by its name. It starts by itself at every login; to start it right away, open PeekBar from your application menu. Needs KDE Plasma 6 on Wayland, on Arch Linux, CachyOS or another Arch-based system.

**Plasma's own bottom panel covers PeekBar**, so remove that panel or move it to another edge: right-click it and choose **Show Panel Configuration**.

## Licence

Free and open source under the [GNU GPL v3 or later](LICENSE). Want to build it yourself? See [BUILDING.md](BUILDING.md).
