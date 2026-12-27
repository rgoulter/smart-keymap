let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap [0, 1, 2, 3, 4, 5] (import "qmk-keymap.json") in
{ layers = result.layers }
