let K = import "keys.ncl" in
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap [0, 1, 2, 3] (import "qmk-keymap.json") in
{
  checks = {
    check_layers = { actual = result.layers, expected = [[K.A & K.hold K.LeftCtrl, K.S & K.hold K.RightShift, K.SPC & K.hold (K.layer_mod.hold 1), K.BSPC], [K.LEFT, K.RGHT, K.TTTT, K.layer_mod.hold 2], [K.N1, K.N2, K.TTTT, K.NO]] },
    check_warnings = { actual = result.warnings, expected = ["review timing for imported tap-hold keycode: LCTL_T(KC_A)", "review timing for imported tap-hold keycode: MT(MOD_RSFT, KC_S)", "review timing for imported tap-hold keycode: LT(1, KC_SPC)"] },
  }
}
