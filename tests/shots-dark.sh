#env DESKTOP=1
open dolphin Dolphin; open kwrite KWrite
check "desktop up" 'names | grep -q org.kde.plasmashell'; sleep 8
xdotool mousemove 640 300; sleep 2; shot hidden
xdotool mousemove 640 799; sleep 1.5; shot shown
