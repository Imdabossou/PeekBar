# Two virtual desktops. With one window its button is at x = 613, without any the list is at 667.
desktops() { dbus-send --session --print-reply --dest=org.kde.KWin /VirtualDesktopManager org.freedesktop.DBus.Properties.Get string:org.kde.KWin.VirtualDesktopManager string:$1; }
first() { desktops desktops | grep -A1 "uint32 0" | grep -qF "$(desktops current | grep -o '"[^"]*"')"; }
dbus-send --session --print-reply --dest=org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager.createDesktop uint32:1 string:Two >/dev/null
open kwrite KWrite; show; check "window is listed" 'active 613'
dbus-send --session --print-reply --dest=org.kde.KWin /KWin org.kde.KWin.nextDesktop >/dev/null; check "on the second desktop" '! first'
xdotool mousemove 640 300; check "bar hides" '! up'; show; check "its window is not listed here" '[ "$(lum 560 775)" -lt 5 ]'
click 667 775; shot list; click 730 707; check "all desktops: saved" 'grep -q currentDesktopOnly=false $HOME/.config/peekbar/peekbar.conf'
xdotool mousemove 640 799; check "now it is listed" '[ "$(lum 560 775)" -gt 5 ]'; shot all
click 644 775; check "a click goes to its desktop" first
