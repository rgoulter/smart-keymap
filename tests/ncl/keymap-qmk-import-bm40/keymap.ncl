# LAYOUT_ortho_4x12_1x2uC has 47 logical positions (a 2u spacebar).
# Import in QMK layout order, not a particular firmware's scan order.
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap (std.array.range 0 47) (import "qmk-keymap.json") in
{ layers = result.layers }
