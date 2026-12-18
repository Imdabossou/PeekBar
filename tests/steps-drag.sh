# Dragging something over the bar. With two windows the buttons are at x = 538 (KWrite) and 750 (the source).
open kwrite KWrite
qml6 $P/drag.qml >$O/drag.log 2>&1 & W=$!
check "source opens" 'windows Source | grep -q "0_{"'
xdotool mousemove 640 300; check "bar hides" '[ "$(lum 400 760)" = "$(lum 400 700)" ]'
xdotool mousemove 100 100 mousedown 1; for x in 120 150 200; do xdotool mousemove $x 150; sleep 0.1; done
check "drag starts" 'grep -q started $O/drag.log'
xdotool mousemove 640 790 mousemove 640 799; check "dragging to the strip slides the bar up" '[ "$(lum 400 760)" != "$(lum 400 700)" ]'
xdotool mousemove 540 775; check "holding over a button raises its window" 'active 538'; shot raised
xdotool mouseup 1; check "a drop on the bar is refused" 'grep -q kept $O/drag.log'
kill $W
