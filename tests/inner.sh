exec >$O/result.log 2>&1
dbus-update-activation-environment --all
[ $SCALE = 1 ] || kscreen-doctor output.Virtual-0.scale.$SCALE
# Dark counts as already set in an empty home, and then nothing is written and programs fall back to light. So light goes first.
plasma-apply-colorscheme BreezeLight; [ $THEME = dark ] && plasma-apply-colorscheme BreezeDark
[ "$DESKTOP" ] && [ $THEME = dark ] && plasma-apply-lookandfeel -a org.kde.breezedark.desktop
kbuildsycoca6 >/dev/null 2>&1
[ "$DESKTOP" ] && { plasmashell --no-respawn >$O/shell.log 2>&1 & SH=$!
  # PeekBar sits at the bottom, so Plasma's panel moves to the top.
  for _ in $(seq 200); do dbus-send --session --print-reply=literal --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript string:'if (panels().length) { panels()[0].location = "top"; print("moved") }' 2>/dev/null | grep -q moved && break; sleep 0.1; done
}
check() { for _ in $(seq 80); do eval "$2" && { echo "ok    $1"; return; }; sleep 0.1; done; echo "FAIL  $1"; grab fail-$((++n)); }
grab() { spectacle -b -n -f -o $O/$1.png >/dev/null 2>&1; }
# Saves a screenshot once the picture has stopped changing.
shot() { local a b; for _ in $(seq 12); do grab $1; b=$(magick $O/$1.png rgb:- | md5sum); [ "$a" = "$b" ] && break; a=$b; done; echo "shot  $1"; }
# Brightness of one pixel, 0 to 255.
lum() { grab now; magick $O/now.png -background black -alpha remove -alpha off -colorspace Gray -depth 8 -format "%[fx:int(255*p{$1,$2})]" info:; }
# The bar is up when the rows above the strip have something in them. The background here is plain black.
up() { grab now; [ "$(magick $O/now.png -background black -alpha remove -alpha off -crop 100x6+$((${1:-640}-50))+770 +repage -colorspace Gray -format '%[fx:maxima>0.05]' info:)" = 1 ]; }
click() { xdotool mousemove $1 $2; xdotool click ${3:-1}; }
windows() { dbus-send --session --print-reply --dest=org.kde.KWin /WindowsRunner org.kde.krunner1.Match string:"$1" 2>/dev/null; }
# One property of the first window whose title matches, such as: info KWrite minimized
info() { local id; id=$(windows "$1" | grep -o '0_{[^}]*}' | head -1); dbus-send --session --print-reply --dest=org.kde.KWin /KWin org.kde.KWin.getWindowInfo string:"${id#0_}" 2>/dev/null | grep -A1 "\"$2\"" | tail -1 | awk '{print $NF}'; }
# The active window's button has a bright line along its top.
active() { [ "$(lum $1 749)" -gt 110 ]; }
show() { xdotool mousemove ${1:-640} 799; check "bar slides up" up; }
open() { $1 >/dev/null 2>&1 & check "$1 opens" "windows ${2:-$1} | grep -qi '0_{'"; }
names() { dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.ListNames; }
start() { $B/peekbar >>$O/peekbar.log 2>&1 & BAR=$!; }
trap 'kill $BAR $SH 2>/dev/null' EXIT
start
. $P/$STEPS.sh
if [ "$ENDED" ] || kill -0 $BAR 2>/dev/null; then echo "ok    no crash"; else echo "FAIL  PeekBar crashed"; fi
echo "--- log"; sort -u $O/peekbar.log | head -20
