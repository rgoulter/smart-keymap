#include "keyboard_test_ceedling_fixture.h"

#ifdef SUITE_KEYBOARD

#include "unity.h"

#include "hid_keycodes.h"
#include "smart_keymap.h"

void setUp(void) {}

void tearDown(void) {}

void test_copy_hid_boot_keyboard_report(void) {
  uint8_t expected_report[8] = {0, 0, 0, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  keymap_init();
  keymap_tick(actual_report);

  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keypress(void) {
  uint8_t expected_report[8] = {0, 0, KC_A, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  keymap_init();

  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);

  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keyrelease(void) {
  uint8_t expected_report[8] = {0, 0, 0, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press then release key A
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventRelease, .value = KM_KEY_A});
  keymap_tick(actual_report);

  // assert: empty report
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keypress_sequence_da_db(void) {
  uint8_t expected_report[8] = {0, 0, KC_A, KC_B, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press A then B
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_B});
  keymap_tick(actual_report);

  // assert: report shows A then B
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keypress_sequence_db_da(void) {
  uint8_t expected_report[8] = {0, 0, KC_B, KC_A, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press B then A
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_B});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);

  // assert: report shows B then A
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keypress_sequence_da_db_ub(void) {
  uint8_t expected_report[8] = {0, 0, KC_A, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press A, press B, release B
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_B});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventRelease, .value = KM_KEY_B});
  keymap_tick(actual_report);

  // assert: only A remains in report
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_keypress_sequence_da_db_ua(void) {
  uint8_t expected_report[8] = {0, 0, KC_B, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press A, press B, release A
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_B});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventRelease, .value = KM_KEY_A});
  keymap_tick(actual_report);

  // assert: only B remains in report
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_keyboard_double_keypress(void) {
  uint8_t expected_report[8] = {0, 0, KC_A, 0, 0, 0, 0, 0};
  KeymapHidReport report = {};
  KeymapHidReport *actual_report = &report;

  // assemble: init keymap
  keymap_init();

  // act: press A twice
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_KEY_A});
  keymap_tick(actual_report);

  // assert: report still shows a single A
  TEST_ASSERT_EQUAL_UINT8_ARRAY(expected_report, actual_report->keyboard, 8);
}

void test_normal_keys_do_not_fill_chord_context(void) {
  KeymapHidReport report = {};
  const uint16_t keys[] = {KM_KEY_A, KM_KEY_B, KM_KEY_C, KM_KEY_D, KM_KEY_E};
  const uint8_t held[8] = {0, 0, KC_A, KC_B, KC_C, KC_D, KC_E, 0};
  const uint8_t released[8] = {0};

  // assemble: a keymap with a two-key chord and five ordinary keys.
  keymap_init();

  // act: hold more ordinary keys than the old chord context could track.
  for (unsigned i = 0; i < sizeof(keys) / sizeof(keys[0]); ++i) {
    keymap_register_input_event((struct KeymapInputEvent){
        .event_type = KeymapEventPress, .value = keys[i]});
    keymap_tick(&report);
  }

  // assert: all five keys remain in the report, then release cleanly.
  TEST_ASSERT_EQUAL_UINT8_ARRAY(held, report.keyboard, 8);
  for (unsigned i = 0; i < sizeof(keys) / sizeof(keys[0]); ++i) {
    keymap_register_input_event((struct KeymapInputEvent){
        .event_type = KeymapEventRelease, .value = keys[i]});
    keymap_tick(&report);
  }
  TEST_ASSERT_EQUAL_UINT8_ARRAY(released, report.keyboard, 8);

  // act: activate the actual chord after normal typing.
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_CHORD_F});
  keymap_tick(&report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventPress, .value = KM_CHORD_G});
  for (unsigned i = 0; i < 10; ++i) {
    keymap_tick(&report);
  }

  // assert: the chord resolves to H and releasing both inputs clears it.
  const uint8_t chord_report[8] = {0, 0, KC_H, 0, 0, 0, 0, 0};
  TEST_ASSERT_EQUAL_UINT8_ARRAY(chord_report, report.keyboard, 8);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventRelease, .value = KM_CHORD_F});
  keymap_tick(&report);
  keymap_register_input_event((struct KeymapInputEvent){
      .event_type = KeymapEventRelease, .value = KM_CHORD_G});
  keymap_tick(&report);
  TEST_ASSERT_EQUAL_UINT8_ARRAY(released, report.keyboard, 8);
}

#else
#error "requires SUITE_KEYBOARD"
#endif
