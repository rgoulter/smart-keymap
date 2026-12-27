let K = import "keys.ncl" in
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap [0, 1, 2, 3, 4, 5] (import "qmk-keymap.json") in
{
  checks = {
    check_layers = { actual = result.layers, expected = [[K.NO, K.NO, K.NO, K.NO, K.NO, K.A], [K.TTTT, K.TTTT, K.TTTT, K.TTTT, K.TTTT, K.TTTT]] },
    check_warnings = { actual = result.warnings, expected = ["dropped unsupported top-level feature: combos", "dropped unsupported tap dance keycode: TD(0)", "dropped unsupported dynamic macro keycode: DM_REC1", "dropped unsupported tap-hold (layer-tap) keycode: LT(1,KC_EXLM)", "dropped unsupported tap-hold keycode: MT(MOD_LCTL|MOD_LSFT,KC_A)", "dropped unrecognised keycode: UNRECOGNISED"] },
  }
}
