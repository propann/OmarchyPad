#include "status_led.h"

#include <stdint.h>
#include "hardware/clocks.h"
#include "hardware/pio.h"
#include "pico/stdlib.h"
#include "ws2812.pio.h"

#define WS2812_PIN 16
#define WS2812_PIO pio1
#define WS2812_SM 0

static bool ready;

static void put_rgb(uint8_t red, uint8_t green, uint8_t blue) {
  if (!ready) return;
  const uint32_t grb = ((uint32_t)green << 16) | ((uint32_t)red << 8) | blue;
  pio_sm_put_blocking(WS2812_PIO, WS2812_SM, grb << 8);
}

void status_led_init(void) {
  const uint offset = pio_add_program(WS2812_PIO, &ws2812_program);
  pio_sm_config config = ws2812_program_get_default_config(offset);
  sm_config_set_sideset_pins(&config, WS2812_PIN);
  sm_config_set_out_shift(&config, false, true, 24);
  sm_config_set_fifo_join(&config, PIO_FIFO_JOIN_TX);
  const float divider = (float)clock_get_hz(clk_sys) / (800000.0f * 10.0f);
  sm_config_set_clkdiv(&config, divider);
  pio_gpio_init(WS2812_PIO, WS2812_PIN);
  pio_sm_set_consecutive_pindirs(WS2812_PIO, WS2812_SM, WS2812_PIN, 1, true);
  pio_sm_init(WS2812_PIO, WS2812_SM, offset, &config);
  pio_sm_set_enabled(WS2812_PIO, WS2812_SM, true);
  ready = true;
  put_rgb(0, 0, 5);
}

void status_led_set(status_led_state_t state) {
  switch (state) {
    case STATUS_LED_ERROR:   put_rgb(10, 0, 0); break;
    case STATUS_LED_WAITING: put_rgb(0, 0, 5); break;
    case STATUS_LED_USB:     put_rgb(8, 3, 0); break;
    case STATUS_LED_DFU:     put_rgb(0, 10, 0); break;
  }
}
