# Import a QMK Configurator keymap

Use `import-qmk-keymap.ncl` to convert a QMK JSON keymap into Smart Keymap's
 Nickel layer definitions.

## Example

QMK's JSON arrays follow the keyboard's `LAYOUT` order.
Smart Keymap's key indices follow the board's key order, which may differ.

For a 2×2 board, suppose QMK lays out keys in rows but Smart Keymap numbers
 them in columns:

```text
QMK layout     Smart Keymap
  0  1           0  2
  2  3           1  3
```

For each Smart Keymap index, specify the corresponding QMK index.
Here the index array is `[0, 2, 1, 3]`, so a QMK layer of
 `["KC_A", "KC_B", "KC_C", "KC_D"]` becomes
 `[K.A, K.C, K.B, K.D]`.
The same mapping is applied to every layer.

Save the Configurator export as `qmk-keymap.json` and create
 `qmk-import.ncl` alongside it:

```nickel
let { to_smart_keymap, .. } = import "import-qmk-keymap.ncl" in
to_smart_keymap [0, 2, 1, 3] (import "qmk-keymap.json")
```

The result contains `layers` and `warnings`.
Check the warnings with:

```sh
nickel eval --import-path /path/to/smart-keymap/ncl --field warnings qmk-import.ncl
```

For example, `TD(0)` becomes a no-op key (`K.NO`) and produces
 the warning `dropped unsupported tap dance keycode: TD(0)`.

After reviewing the warnings, use the layers in `keymap.ncl`:

```nickel
let result = import "qmk-import.ncl" in
{ layers = result.layers }
```

## Supported features

- Keyboard, keypad and consumer/media keycodes.
- Transparent and no-op keys, bootloader and Caps Word keys.
- Single-modifier keycodes such as `LCTL(KC_C)`.
- Layer switches: `MO`, `TG`, `TO`, `DF` and `OSL`.
  `TO(n)` selects active layers, while `DF(n)` sets the default layer.
- Single-modifier mod-taps, such as `LCTL_T(KC_A)` and `MT(MOD_LCTL,KC_A)`,
   and numeric layer-taps, such as `LT(1,KC_SPC)`.
- Space Cadet, Repeat and Alternate Repeat keys.

### Configuration differences

- Tap-hold and Space Cadet keys use Smart Keymap's timing and interruption
   settings.
  Review the tapping term and any QMK-specific callbacks.
- `LT(0,KC_A)` taps A and has a no-op hold, assuming the default layer is 0.
- Repeat history rules may differ between QMK and Smart Keymap.
  Configure `config.history.alt_repeat` for Alternate Repeat.

### Requires manual conversion

- Tap-hold expressions with multiple modifiers or shifted tap keycodes.
- Tap dance and macros.
  Smart Keymap supports tap dance, but QMK JSON does not include the
   definitions needed to translate `TD(n)`.
- Tri-layer controls such as `TL_LOWR` and `TL_UPPR`.
- Lighting and debug controls.
- Other unrecognised keycodes and JSON fields, including combos and overrides.

Unsupported keycodes become no-op keys and produce warnings.
Unsupported top-level JSON fields also produce warnings.

## Examples

- [Layer switches](../tests/ncl/keymap-qmk-import-layers/keymap.ncl).
- [Home-row mod-taps and thumb layer-taps](../tests/ncl/keymap-qmk-import-tap-hold/keymap.ncl).
- [Unsupported keycodes](../tests/ncl/keymap-qmk-import-unsupported/check-qmk-import.ncl).
- [BM16S](../tests/ncl/keymap-qmk-import-bm16s/keymap.ncl): keypad, media,
   Space Cadet and history keys.
- [BM40HSRGB rev2](../tests/ncl/keymap-qmk-import-bm40/keymap.ncl): a 47-key,
   four-layer layout with symbols and media keys.
  Its tri-layer controls need manual configuration before the upper layers
   can be reached.

## References

- [QMK Configurator keymap JSON](https://docs.qmk.fm/configurator_default_keymaps)
- [QMK Mod-Tap](https://docs.qmk.fm/mod_tap)
- [QMK Tap-Hold Configuration](https://docs.qmk.fm/tap_hold)
