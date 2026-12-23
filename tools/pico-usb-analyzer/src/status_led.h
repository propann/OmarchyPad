#pragma once

typedef enum {
  STATUS_LED_ERROR,
  STATUS_LED_WAITING,
  STATUS_LED_USB,
  STATUS_LED_DFU
} status_led_state_t;

void status_led_init(void);
void status_led_set(status_led_state_t state);
