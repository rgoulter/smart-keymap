# QMK BM16S layout positions are row-major; this fixture uses that same
# logical key order, without claiming a physical Smart Keymap firmware port.
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap (std.array.range 0 16) (import "qmk-keymap.json") in
{ layers = result.layers }
