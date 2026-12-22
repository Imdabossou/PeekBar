# Nothing pinned and nothing open: the bar is only the list button, 70 wide.
show; click 613 775 3; click 660 735; check "unpinned" 'grep -q "pinned=\[\]" $HOME/.config/peekbar/peekbar.conf'
xdotool mousemove 640 300; check "bar hides" '! { grab now; [ "$(magick $O/now.png -background black -alpha remove -alpha off -crop 60x6+610+770 +repage -colorspace Gray -format "%[fx:maxima>0.05]" info:)" = 1 ]; }'
check "strip is as wide as the bar" '[ "$(lum 608 798)" -gt 220 ] && [ "$(lum 602 798)" = 0 ]'
xdotool mousemove 607 799; check "the end of the strip works" '[ "$(lum 640 752)" -gt 5 ]'; sleep 1; check "and the bar stays" '[ "$(lum 640 752)" -gt 5 ]'; shot empty
