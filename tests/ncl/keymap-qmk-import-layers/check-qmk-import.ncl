let K = import "keys.ncl" in
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap [0, 2, 1, 3] (import "qmk-keymap.json") in
{
  checks = {
    check_layers = { actual = result.layers, expected = [[K.A, K.layer_mod.hold 1, K.layer_mod.set_active_layers_to [1], K.ENT], [K.ESC, K.layer_mod.set_default 1, K.TTTT, K.BOOT]] },
    check_warnings = { actual = result.warnings, expected = [] },
  }
}
