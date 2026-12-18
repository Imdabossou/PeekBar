# Everyday use. With one pinned program and two windows the buttons are at x = 405, 538 and 750, and the list is at 878.
open kwrite KWrite; open konsole Konsole
xdotool mousemove 640 300; check "bar hides" '! up'
check "white strip stays" '[ "$(lum 640 798)" -gt 220 ]'
xdotool mousemove 100 799; sleep 1; check "the edge beside the strip does nothing" '! up'
show; check "active window is highlighted" 'active 750 && ! active 538'; shot shown
click 538 775; check "click switches window" 'active 538 && ! active 750'
click 538 775; check "click on the active window minimises it" '[ "$(info KWrite minimized)" = true ]'; shot minimised
click 538 775; check "click brings it back" '[ "$(info KWrite minimized)" = false ] && active 538'
click 750 775 3; shot context; click 800 701; check "menu: maximise" '[ "$(info Konsole maximizeHorizontal)" = 3 ] || [ "$(info Konsole maximizeVertical)" != 0 ]'; shot maximised
xdotool mousemove 640 300; sleep 1; check "strip stays above a maximised window" '[ "$(lum 640 798)" -gt 220 ]'; shot maximised-hidden
show; click 878 775; shot list; click 960 649; check "list switches window" 'active 750'
click 878 775; click 960 620; check "list switches back" 'active 538'
# Pin KWrite: its icon joins the folder, and the windows move along by 27.
click 538 775 3; click 600 638; check "pinned and saved" 'grep -q org.kde.kwrite $HOME/.config/peekbar/peekbar.conf'; shot pinned
kill $BAR; wait $BAR 2>/dev/null; start; check "pin survives a restart" 'show >/dev/null; [ "$(lum 432 775)" -gt 60 ]'; shot restarted
$B/peekbar 2>&1 | grep -q "already running" && echo "ok    second copy refuses" || echo "FAIL  second copy refuses"
click 432 775 3; click 480 735; check "unpinned" '! grep -q org.kde.kwrite $HOME/.config/peekbar/peekbar.conf'; shot unpinned
show; click 405 775; check "pinned folder opens Dolphin" 'names | grep -q org.kde.dolphin'; shot dolphin
