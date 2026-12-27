let K = import "keys.ncl" in
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
let result = to_smart_keymap (std.array.range 0 47) (import "qmk-keymap.json") in
let trns = K.TTTT in
{
  checks = {
    check_layers = {
      actual = result.layers,
      expected = [
        [K.TAB, K.Q, K.W, K.E, K.R, K.T, K.Y, K.U, K.I, K.O, K.P, K.BSPC]
        @ [K.ESC, K.A, K.S, K.D, K.F, K.G, K.H, K.J, K.K, K.L, K.Semicolon, K.Quote]
        @ [K.LeftShift, K.Z, K.X, K.C, K.V, K.B, K.N, K.M, K.Comma, K.Dot, K.Slash, K.ENT]
        @ [K.NO, K.LeftCtrl, K.LeftAlt, K.LeftGUI, K.NO, K.SPC, K.NO, K.LEFT, K.DOWN, K.UP, K.RGHT],
        [K.Tilde, K.Exclaim, K.At, K.Hash, K.Dollar, K.Percent, K.Caret, K.Ampersand, K.Asterisk, K.LeftParen, K.RightParen, K.BSPC]
        @ [K.DEL, K.F1, K.F2, K.F3, K.F4, K.F5, K.F6, K.Underscore, K.Plus, K.LeftCurlyBracket, K.RightCurlyBracket, K.Pipe]
        @ [trns, K.F7, K.F8, K.F9, K.F10, K.F11, K.F12, K.NonUSHash & K.LeftShift, K.NonUSBackslash & K.LeftShift, K.Home, K.End, trns]
        @ [trns, trns, trns, trns, trns, trns, trns, K.ScanNext, K.VolumeDown, K.VolumeUp, K.PlayPause],
        [K.Grave, K.N1, K.N2, K.N3, K.N4, K.N5, K.N6, K.N7, K.N8, K.N9, K.N0, K.BSPC]
        @ [K.DEL, K.F1, K.F2, K.F3, K.F4, K.F5, K.F6, K.Minus, K.Equals, K.LeftBracket, K.RightBracket, K.Backslash]
        @ [trns, K.F7, K.F8, K.F9, K.F10, K.F11, K.F12, K.NonUSHash, K.NonUSBackslash, K.PageUp, K.PageDown, trns]
        @ [trns, trns, trns, trns, trns, trns, trns, K.ScanNext, K.VolumeDown, K.VolumeUp, K.PlayPause],
        [trns, K.BOOT, K.NO, K.NO, K.NO, K.NO, K.NO, K.NO, K.NO, K.NO, K.NO, K.DEL]
        @ std.array.replicate 35 trns,
      ],
    },
    check_warnings = {
      actual = result.warnings,
      expected = [
        "dropped unsupported RGB lighting keycode: RM_TOGG",
        "dropped unsupported tri-layer keycode: ANY(TL_LOWR)",
        "dropped unsupported tri-layer keycode: ANY(TL_UPPR)",
        "dropped unsupported debug keycode: DB_TOGG",
        "dropped unsupported RGB lighting keycode: RM_TOGG",
        "dropped unsupported RGB lighting keycode: RM_NEXT",
        "dropped unsupported RGB lighting keycode: RM_HUEU",
        "dropped unsupported RGB lighting keycode: RM_HUED",
        "dropped unsupported RGB lighting keycode: RM_SATU",
        "dropped unsupported RGB lighting keycode: RM_SATD",
        "dropped unsupported RGB lighting keycode: RM_VALU",
        "dropped unsupported RGB lighting keycode: RM_VALD",
      ],
    },
  },
}
