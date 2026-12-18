# The bar follows the colour scheme, also when it changes while PeekBar runs. Empty, its ≡ button is centred on x = 667.
show; check "dark theme, dark bar" '[ "$(lum 640 752)" -lt 110 ]'
plasma-apply-colorscheme BreezeLight; check "switches to light" '[ "$(lum 640 752)" -gt 170 ]'
plasma-apply-colorscheme BreezeDark; check "switches back to dark" '[ "$(lum 640 752)" -lt 110 ]'
