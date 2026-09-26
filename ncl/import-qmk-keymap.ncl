# Import a QMK Configurator-style `keymap.json` (a `layout` + `layers` array
#  of QMK keycode strings) into smart-keymap's Nickel authoring shape.
#
# Usage:
#   let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
#   import "my-qmk-keymap.json" |> to_smart_keymap board_index_order
#
# `board_index_order` remaps physical key positions: QMK's per-keyboard
#  `LAYOUT` macro order rarely matches the order a smart-keymap board scans
#  its keys in, so callers give the QMK layout index for each smart-keymap
#  key position (`board_index_order.[i]` is the QMK index for the key at
#  smart-keymap position `i`).
#
# Unsupported QMK features (tap dance, macros, and any top-level
#  fields this module doesn't recognise, e.g. combos/overrides) are dropped
#  rather than guessed at, and reported in the `warnings` array.
# Mod-tap and layer-tap use Smart Keymap tap-hold defaults. QMK timing
#  settings and C callbacks are not represented by Configurator keycodes.
let K = import "keys.ncl" in

{
  keycode_to_key_field = import "qmk-keycode-to-key-field.ncl",

  # Codes with no `keys.ncl` field lookup: literal/special-cased results.
  keycode_to_key = {
    KC_TRNS = K.TTTT,
    KC_TRANSPARENT = K.TTTT,
    "_______" = K.TTTT,

    KC_NO = K.XXXX,
    "XXXXXXX" = K.XXXX,

    QK_BOOT = K.BOOT,
    QK_BOOTLOADER = K.BOOT,
    RESET = K.BOOT,
    CW_TOGG = K.caps_word.toggle,
    QK_CAPS_WORD_TOGGLE = K.caps_word.toggle,
  },

  # Similar native history keys, but QMK's remembering rules and default
  #  alternate table differ from Smart Keymap's.
  history_keys = {
    QK_REP = {
      key = K.history.repeat,
      warning = "review repeat history semantics for QK_REP",
    },
    QK_REPEAT_KEY = {
      key = K.history.repeat,
      warning = "review repeat history semantics for QK_REPEAT_KEY",
    },
    QK_AREP = {
      key = K.history.alt_repeat,
      warning = "configure config.history.alt_repeat for QK_AREP (QMK defaults not imported)",
    },
    QK_ALT_REPEAT_KEY = {
      key = K.history.alt_repeat,
      warning = "configure config.history.alt_repeat for QK_ALT_REPEAT_KEY (QMK defaults not imported)",
    },
  },

  # Space Cadet keys use native tap-hold; QMK may override tap actions in C.
  space_cadet_keys = {
    SC_LCPO = K.LeftParen & K.hold K.LeftCtrl,
    SC_RCPC = K.N0 & K.RightShift & K.hold K.RightCtrl,
    SC_LSPO = K.LeftParen & K.hold K.LeftShift,
    SC_RSPC = K.N0 & K.RightShift & K.hold K.RightShift,
    SC_LAPO = K.LeftParen & K.hold K.LeftAlt,
    SC_RAPC = K.N0 & K.RightShift & K.hold K.RightAlt,
    SC_SENT = K.ENT & K.hold K.RightShift,
  },

  # Layer-switching functions: `NAME(number)`.
  layer_switch_fns = {
    MO = K.layer_mod.hold,
    TG = K.layer_mod.toggle,
    # QMK TO(n) activates layer n and turns off the other non-default layers,
    #  which is set_active_layers_to rather than set_default.
    TO = fun n => K.layer_mod.set_active_layers_to [n],
    DF = K.layer_mod.set_default,
    OSL = K.layer_mod.sticky,
  },

  # Matches `NAME(number)`, such as `MO(1)`.
  layer_switch_match = fun code =>
    std.string.find "^([A-Z]+)\\(([0-9]+)\\)$" code
    |> match {
      { matched = _, groups = [fn_name, layer_num_str], .. } =>
        if std.record.has_field fn_name layer_switch_fns then
          'Some (std.record.get fn_name layer_switch_fns (std.string.to_number layer_num_str))
        else
          'None,
      _ => 'None,
    },

  # QMK modifier constants and common single-mod tap aliases.
  mod_tap_aliases = {
    LCTL_T = K.LeftCtrl,
    RCTL_T = K.RightCtrl,
    LSFT_T = K.LeftShift,
    RSFT_T = K.RightShift,
    LALT_T = K.LeftAlt,
    RALT_T = K.RightAlt,
    LGUI_T = K.LeftGUI,
    RGUI_T = K.RightGUI,
    CTL_T = K.LeftCtrl,
    SFT_T = K.LeftShift,
    ALT_T = K.LeftAlt,
    GUI_T = K.LeftGUI,
  },

  mod_tap_modifiers = {
    MOD_LCTL = K.LeftCtrl,
    MOD_RCTL = K.RightCtrl,
    MOD_LSFT = K.LeftShift,
    MOD_RSFT = K.RightShift,
    MOD_LALT = K.LeftAlt,
    MOD_RALT = K.RightAlt,
    MOD_LGUI = K.LeftGUI,
    MOD_RGUI = K.RightGUI,
  },

  # Only basic tap keycodes fit QMK's MT/LT encoding. Shifted-symbol
  #  aliases have both a key code and modifiers and cannot be encoded.
  tap_key = fun code =>
    if std.record.has_field code keycode_to_key_field then
      let key = std.record.get (std.record.get code keycode_to_key_field) K in
      if std.record.has_field "consumer_code" key || (std.record.has_field "key_code" key && std.record.has_field "modifiers" key) then
        'None
      else
        'Some key
    else
      'None,

  with_tap = fun code hold =>
    tap_key code
    |> match {
      'Some tap => 'Some (tap & K.hold hold),
      'None => 'None,
    },

  # Modifier wrappers are keyboard outputs, never consumer page usages.
  modified_key_wrappers = {
    LCTL = K.LeftCtrl,
    RCTL = K.RightCtrl,
    LSFT = K.LeftShift,
    RSFT = K.RightShift,
    LALT = K.LeftAlt,
    RALT = K.RightAlt,
    LGUI = K.LeftGUI,
    RGUI = K.RightGUI,
    C = K.LeftCtrl,
    S = K.LeftShift,
    A = K.LeftAlt,
    G = K.LeftGUI,
  },

  # Matches `MOD(KEYCODE)`, such as `LCTL(KC_C)`.
  modified_key_match = fun code =>
    std.string.find "^([A-Z]+)\\(([A-Z0-9_]+)\\)$" code
    |> match {
      { matched = _, groups = [fn_name, keycode], .. } =>
        if std.record.has_field fn_name modified_key_wrappers then
          tap_key keycode
          |> match {
            'Some key if std.record.has_field "key_code" key =>
              'Some (key & std.record.get fn_name modified_key_wrappers),
            _ => 'None,
          }
        else
          'None,
      _ => 'None,
    },

  # Matches `MOD_T(KEYCODE)`, `MT(MOD, KEYCODE)`, or `LT(LAYER, KEYCODE)`.
  # Examples: `LCTL_T(KC_A)`, `MT(MOD_LCTL, KC_A)`, `LT(1, KC_SPC)`.
  tap_hold_match = fun code =>
    std.string.find "^([A-Z_]+)\\(([A-Z0-9_]+)(, *([A-Z0-9_]+))?\\)$" code
    |> match {
      { matched = _, groups = [fn_name, first, _, second], .. } =>
        if fn_name == "LT" && std.string.is_match "^[0-9]+$" first then
          let layer = std.string.to_number first in
          if layer == 0 then
            with_tap second K.NO
          else if layer <= 15 then with_tap second (K.layer_mod.hold layer) else 'None
        else if fn_name == "MT" && std.record.has_field first mod_tap_modifiers then
          with_tap second (std.record.get first mod_tap_modifiers)
        else if std.record.has_field fn_name mod_tap_aliases && second == "" then
          with_tap first (std.record.get fn_name mod_tap_aliases)
        else
          'None,
      _ => 'None,
    },

  # Untranslated keycodes receive an explicit warning.
  unsupported_patterns = [
    { regex = "^TL_|^QK_TRI_LAYER_|^ANY\\(TL_", label = "tri-layer" },
    { regex = "^DB_TOGG$|^QK_DEBUG_TOGGLE$", label = "debug" },
    { regex = "^BL_|^QK_BACKLIGHT_", label = "backlight" },
    { regex = "^UG_|^RGB_|^RM_|^QK_UNDERGLOW_|^QK_RGB_MATRIX_", label = "RGB lighting" },
    # Smart Keymap supports tap-hold and tap dance.
    # The importer handles common Configurator tap-hold expressions above.
    # Other expressions and QMK tap-dance definitions require manual conversion.
    { regex = "_T\\(", label = "tap-hold" },
    { regex = "^MT\\(", label = "tap-hold" },
    { regex = "^LT\\(", label = "tap-hold (layer-tap)" },
    { regex = "^TT\\(", label = "tap-toggle (tap-hold-like)" },
    { regex = "^TD\\(", label = "tap dance" },
    { regex = "^DM_", label = "dynamic macro" },
    { regex = "^M\\(", label = "macro" },
    { regex = "^SS_", label = "macro" },
  ],

  unsupported_match = fun code =>
    unsupported_patterns
    |> std.array.filter (fun { regex, .. } => std.string.is_match regex code)
    |> match {
      [{ label, .. }, ..] => 'Some label,
      [] => 'None,
    },

  # Convert one QMK keycode string to `{ key, warning }`, where `warning`
  #  is `null` unless there is a conversion caveat or dropped keycode.
  convert_keycode = fun code =>
    if std.record.has_field code keycode_to_key then
      { key = std.record.get code keycode_to_key, warning = null }
    else if std.record.has_field code history_keys then
      std.record.get code history_keys
    else if std.record.has_field code space_cadet_keys then
      { key = std.record.get code space_cadet_keys, warning = "review timing for imported Space Cadet keycode: %{code}" }
    else if std.record.has_field code keycode_to_key_field then
      { key = std.record.get (std.record.get code keycode_to_key_field) K, warning = null }
    else
      modified_key_match code
      |> match {
        'Some matched_key => { key = matched_key, warning = null },
        'None =>
          layer_switch_match code
          |> match {
            'Some matched_key => { key = matched_key, warning = null },
            'None =>
              tap_hold_match code
              |> match {
                'Some matched_key =>
                  {
                    key = matched_key,
                    warning =
                      if std.string.is_match "^LT\\(0+," code then
                        "review timing and hold action for %{code}: no-op hold assumes default layer 0 and no QMK callback"
                      else
                        "review timing for imported tap-hold keycode: %{code}",
                  },
                'None =>
                  unsupported_match code
                  |> match {
                    'Some label =>
                      { key = K.NO, warning = "dropped unsupported %{label} keycode: %{code}" },
                    'None =>
                      { key = K.NO, warning = "dropped unrecognised keycode: %{code}" },
                  },
              },
          },
      },

  # Reorders one QMK layer's flat keycode array into smart-keymap's board
  #  order, converting each keycode on the way.
  convert_layer = fun board_index_order qmk_layer =>
    board_index_order
    |> std.array.map (fun qmk_index =>
      if qmk_index >= 0 && qmk_index < std.array.length qmk_layer then
        convert_keycode (std.array.at qmk_index qmk_layer)
      else
        {
          key = K.NO,
          warning = "board_index_order refers to out-of-range QMK layout index: %{std.to_string qmk_index}",
        }
    )
    |> (fun converted =>
      {
        keys = converted |> std.array.map (fun { key, .. } => key),
        warnings = converted |> std.array.map (fun { warning, .. } => warning) |> std.array.filter (fun w => w != null),
      }
    ),

  recognised_top_level_fields = ["version", "notes", "documentation", "author", "keyboard", "keymap", "layout", "layers"],

  top_level_warnings = fun qmk_json =>
    qmk_json
    |> std.record.fields
    |> std.array.filter (fun field => !(std.array.elem field recognised_top_level_fields))
    |> std.array.map (fun field => "dropped unsupported top-level feature: %{field}"),

  to_smart_keymap = fun board_index_order qmk_json =>
    let converted_layers = qmk_json.layers |> std.array.map (convert_layer board_index_order) in
    {
      layers = converted_layers |> std.array.map (fun { keys, .. } => keys),
      warnings =
        (top_level_warnings qmk_json)
        @ (converted_layers |> std.array.map (fun { warnings, .. } => warnings) |> std.array.flatten),
    },

  checks.qmk_import = {
    check_layer_switch = {
      actual = layer_switch_match "TO(2)",
      expected = 'Some (K.layer_mod.set_active_layers_to [2]),
    },
    check_modified_key = {
      actual = modified_key_match "LCTL(KC_C)",
      expected = 'Some (K.C & K.LeftCtrl),
    },
    check_mod_tap = {
      actual = tap_hold_match "MT(MOD_LCTL, KC_A)",
      expected = 'Some (K.A & K.hold K.LeftCtrl),
    },
    check_layer_tap = {
      actual = tap_hold_match "LT(1, KC_SPC)",
      expected = 'Some (K.SPC & K.hold (K.layer_mod.hold 1)),
    },
    check_unsupported_tap_hold = {
      actual = tap_hold_match "MT(MOD_LCTL|MOD_LSFT,KC_A)",
      expected = 'None,
    },
    check_dropped_tap_dance = {
      actual = convert_keycode "TD(0)",
      expected = { key = K.NO, warning = "dropped unsupported tap dance keycode: TD(0)" },
    },
    check_layer_remapping = {
      actual = convert_layer [1, 0, 2] ["KC_A", "KC_B"],
      expected = {
        keys = [K.B, K.A, K.NO],
        warnings = ["board_index_order refers to out-of-range QMK layout index: 2"],
      },
    },
  },
}
