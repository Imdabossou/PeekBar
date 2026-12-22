# A window that wants attention. An X11 one, because a Wayland one that asks simply gets the focus here.
QT_QPA_PLATFORM=xcb qml6 $P/attention.qml >$O/attention.log 2>&1 & W=$!
check "caller opens" 'windows Caller | grep -q "0_{"'; open kwrite KWrite
hex() { grab now; magick $O/now.png -alpha off -crop 1x1+$1+$2 +repage -depth 8 txt:- | grep -o '#[0-9A-F]\{6\}'; }
xdotool mousemove 640 300; check "bar hides, white strip" '! up && [ "$(hex 640 798)" = "#F2F2F2" ]'
check "strip takes the accent colour" '[ "$(hex 640 798)" = "#3DAEE9" ]'; shot strip
show; check "its button is marked" '[ "$(hex 500 750)" = "#3DAEE9" ]'; shot button
kill $W; xdotool mousemove 640 300; check "white again once it is gone" '[ "$(hex 640 798)" = "#F2F2F2" ]'
