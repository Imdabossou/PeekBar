# Thirty windows on a small screen: the buttons shrink to icons and everything stays on the screen. Then a full screen window.
#env THEME=light
qml6 $P/windows.qml -- 30 normal >$O/windows.log 2>&1 & W=$!
check "thirty windows" '[ "$(windows "& more" | grep -o "0_{[^}]*}" | sort -u | wc -l)" = 30 ]'
show; shot many; check "both rounded corners are on the screen" '[ "$(lum 0 748)" = 0 ] && [ "$(lum 1279 748)" = 0 ]'
kill $W; check "all closed" '! windows more | grep -q "0_{"'; shot none
xdotool mousemove 640 300; check "bar hides" '! up'
qml6 $P/windows.qml -- 1 full >$O/windows.log 2>&1 & W=$!
check "full screen window covers the strip" '[ "$(lum 640 798)" -lt 100 ] && [ "$(lum 640 798)" -gt 20 ]'; shot full
kill $W
