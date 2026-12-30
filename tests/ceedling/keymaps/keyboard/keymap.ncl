let K = import "keys.ncl" in

{
  chords = [{ indices = [5, 6], key = K.H }],

  keys = [
    K.A,
    K.B,
    K.C,
    K.D,
    K.E,
    K.F,
    K.G,
  ],

  ceedling_fixture = {
    suite = "KEYBOARD",
    KEY_A = 0,
    KEY_B = 1,
    KEY_C = 2,
    KEY_D = 3,
    KEY_E = 4,
    CHORD_F = 5,
    CHORD_G = 6,
  },
}
