#env DESKTOP=1
#env THEME=light
open dolphin Dolphin; open kwrite KWrite
check "desktop up" 'names | grep -q org.kde.plasmashell'; sleep 8
xdotool mousemove 640 799; sleep 1.5; click 878 775; sleep 1; shot list
