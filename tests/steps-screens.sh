# Two monitors, light theme.
#env OUTPUTS=2
#env THEME=light
open kwrite KWrite
xdotool mousemove 640 300; check "both hide" '! up 640 && ! up 1920'
check "a strip on each" '[ "$(lum 640 798)" -gt 220 ] && [ "$(lum 1920 798)" -gt 220 ]'; shot strips
xdotool mousemove 1920 799; check "only the second slides up" 'up 1920 && ! up 640'; shot second
click 1924 775 3; shot second-menu
click 1200 100; xdotool mousemove 640 300; check "both hide again" '! up 640 && ! up 1920'
kscreen-doctor output.Virtual-1.disable; check "unplugged" 'grab now; [ "$(magick identify -format %w $O/now.png)" = 1280 ]'
show; xdotool mousemove 640 300; check "still hides" '! up'
kscreen-doctor output.Virtual-1.enable; check "plugged in again, with a strip on each" 'grab now; [ "$(magick identify -format %w $O/now.png)" = 2560 ] && [ "$(lum 640 798)" -gt 220 ] && [ "$(lum 1920 798)" -gt 220 ]'
check "no login preview this time" '! up 640 && ! up 1920'
xdotool mousemove 1920 799; check "the second one works" 'up 1920'
