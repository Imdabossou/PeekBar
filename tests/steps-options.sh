# The options in the list menu. With one window the buttons are at x = 511 and 644, and the list is at 773.
open kwrite KWrite
show; click 644 775 3; click 700 701; check "maximised" '[ "$(info KWrite maximizeHorizontal)" != 0 ]'
click 773 775; shot options; click 850 678; check "always shown: saved" 'grep -q autoHide=false $HOME/.config/peekbar/peekbar.conf'
xdotool mousemove 640 300; sleep 1; check "always shown: stays" up
check "always shown: windows make room" '[ "$(info KWrite height | cut -d. -f1)" -le 748 ]'; shot always
click 644 775 3; click 700 730; check "menu: close" '! windows KWrite | grep -q "0_{"'; shot closed
click 667 775; shot empty; click 750 736; check "menu: quit" '! kill -0 $BAR 2>/dev/null'; ENDED=1
[ "$(env -u WAYLAND_DISPLAY -u DISPLAY -u XDG_RUNTIME_DIR $B/peekbar --version)" = "PeekBar $(sed -n 's/^project(peekbar VERSION \([0-9.]*\).*/\1/p' $P/../CMakeLists.txt)" ] && echo "ok    version" || echo "FAIL  version"
