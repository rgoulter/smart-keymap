let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap [0, 2, 1, 3] (import "qmk-keymap.json") in
{ layers = result.layers }
