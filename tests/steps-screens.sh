# Two monitors, light theme.
#env OUTPUTS=2
#env THEME=light
open kwrite KWrite
xdotool mousemove 640 300; check "both hide" '! up 640 && ! up 1920'
check "a strip on each" '[ "$(lum 640 798)" -gt 220 ] && [ "$(lum 1920 798)" -gt 220 ]'; shot strips
xdotool mousemove 1920 799; check "only the second slides up" 'up 1920 && ! up 640'; shot second
click 1924 775 3; shot second-menu
