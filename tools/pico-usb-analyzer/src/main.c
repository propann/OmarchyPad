#include <stdio.h>
#include <string.h>
#include "hardware/adc.h"
#include "hardware/clocks.h"
#include "oled_ssd1306.h"
#include "pico/multicore.h"
#include "pico/stdlib.h"
#include "pio_usb.h"
#include "status_led.h"
#include "tusb.h"

#ifndef DFU_WATCH_NATIVE_USB_HOST
#define DFU_WATCH_NATIVE_USB_HOST 0
#endif
#ifndef DFU_WATCH_VBUS_SENSE
#define DFU_WATCH_VBUS_SENSE 0
#endif

// Analyse USB standard uniquement : pas de requêtes spécifiques à un appareil,
// pas de lecture du numéro de série et aucune commande de modification.
static void log_line(const char *text) {
#if DFU_WATCH_NATIVE_USB_HOST
  (void)text;
#else
  tud_cdc_write_str(text);
  tud_cdc_write_flush();
#endif
}

static volatile bool device_connected;
static volatile bool host_ready;
static volatile bool descriptor_ready;
static volatile bool configuration_ready;
static volatile bool descriptor_failed;
static volatile bool state_dirty;
static volatile uint16_t device_vid;
static volatile uint16_t device_pid;
static volatile uint16_t device_bcd_usb;
static volatile uint8_t device_class;
static volatile uint8_t device_subclass;
static volatile uint8_t device_protocol;
static volatile uint8_t device_ep0_size;
static volatile uint8_t device_configurations;
static volatile uint8_t interface_count;
static volatile uint8_t endpoint_count;
static volatile uint8_t first_interface_class;
static volatile uint8_t first_interface_subclass;
static volatile uint8_t first_interface_protocol;
static volatile bool dfu_interface_found;
static volatile uint8_t dfu_interface_number;
static volatile uint32_t device_connected_since_ms;
static volatile uint16_t configuration_length;
static volatile bool configuration_truncated;
static volatile uint16_t usb_event_count;
static volatile uint8_t device_addr;
static bool oled_available;

static tusb_desc_device_t usb_device_descriptor;
static uint8_t usb_configuration_descriptor[CFG_TUH_ENUMERATION_BUFSIZE];

static void configuration_descriptor_cb(tuh_xfer_t *xfer) {
  if (xfer->result != XFER_RESULT_SUCCESS || xfer->actual_len < 9 ||
      usb_configuration_descriptor[1] != TUSB_DESC_CONFIGURATION ||
      usb_configuration_descriptor[0] < 9) {
    descriptor_failed = true;
    state_dirty = true;
    return;
  }

  const uint8_t *desc = usb_configuration_descriptor;
  configuration_length = (uint16_t)desc[2] | ((uint16_t)desc[3] << 8);
  configuration_truncated = configuration_length > xfer->actual_len;
  interface_count = 0;
  endpoint_count = 0;
  first_interface_class = 0;
  first_interface_subclass = 0;
  first_interface_protocol = 0;
  dfu_interface_found = false;

  size_t offset = 0;
  while (offset + 2 <= xfer->actual_len) {
    const uint8_t length = desc[offset];
    const uint8_t type = desc[offset + 1];
    if (length < 2 || offset + length > xfer->actual_len) break;
    if (type == TUSB_DESC_INTERFACE && length >= 9) {
      if (interface_count == 0) {
        first_interface_class = desc[offset + 5];
        first_interface_subclass = desc[offset + 6];
        first_interface_protocol = desc[offset + 7];
      }
      // USB DFU mode is identified by the interface triple FE/01/02.
      // This monitor only observes descriptors; it never sends DFU requests.
      if (desc[offset + 5] == 0xfe && desc[offset + 6] == 0x01 &&
          desc[offset + 7] == 0x02) {
        dfu_interface_found = true;
        dfu_interface_number = desc[offset + 2];
      }
      ++interface_count;
    } else if (type == TUSB_DESC_ENDPOINT && length >= 7) {
      ++endpoint_count;
    }
    offset += length;
  }
  configuration_ready = true;
  state_dirty = true;
}

static void device_descriptor_cb(tuh_xfer_t *xfer) {
  if (xfer->result != XFER_RESULT_SUCCESS || xfer->actual_len < sizeof(tusb_desc_device_t)) {
    descriptor_failed = true;
    state_dirty = true;
    return;
  }

  device_bcd_usb = usb_device_descriptor.bcdUSB;
  device_class = usb_device_descriptor.bDeviceClass;
  device_subclass = usb_device_descriptor.bDeviceSubClass;
  device_protocol = usb_device_descriptor.bDeviceProtocol;
  device_ep0_size = usb_device_descriptor.bMaxPacketSize0;
  device_configurations = usb_device_descriptor.bNumConfigurations;
  descriptor_ready = true;
  if (!tuh_descriptor_get_configuration(xfer->daddr, 0,
                                        usb_configuration_descriptor,
                                        sizeof(usb_configuration_descriptor),
                                        configuration_descriptor_cb, 0)) {
    descriptor_failed = true;
    state_dirty = true;
  }
}

#if !DFU_WATCH_NATIVE_USB_HOST
void tud_cdc_line_state_cb(uint8_t interface, bool dtr, bool rts) {
  (void)interface;
  (void)rts;
  if (dtr) log_line("Console CDC active; USB analyzer ready.\r\n");
}
#endif

void tuh_mount_cb(uint8_t dev_addr) {
  uint16_t vid = 0, pid = 0;
  tuh_vid_pid_get(dev_addr, &vid, &pid);
  device_addr = dev_addr;
  device_vid = vid;
  device_pid = pid;
  descriptor_ready = false;
  configuration_ready = false;
  descriptor_failed = false;
  device_connected = true;
  device_connected_since_ms = to_ms_since_boot(get_absolute_time());
  dfu_interface_found = false;
  ++usb_event_count;
  state_dirty = true;
  if (!tuh_descriptor_get_device(dev_addr, &usb_device_descriptor,
                                 sizeof(usb_device_descriptor), device_descriptor_cb, 0)) {
    descriptor_failed = true;
    state_dirty = true;
  }
}

void tuh_umount_cb(uint8_t dev_addr) {
  (void)dev_addr;
  device_connected = false;
  dfu_interface_found = false;
  descriptor_ready = false;
  ++usb_event_count;
  state_dirty = true;
}

static void usb_host_core1(void) {
#if DFU_WATCH_NATIVE_USB_HOST
  const tusb_rhport_init_t host_init = {
    .role = TUSB_ROLE_HOST,
    .speed = TUSB_SPEED_AUTO
  };
  host_ready = tusb_rhport_init(0, &host_init);
#else
  sleep_ms(20);
  pio_usb_configuration_t cfg = PIO_USB_DEFAULT_CONFIG;
  // GPIO 2 = D+, GPIO 3 = D- (adapter seulement après validation du montage).
  cfg.pin_dp = 2;
  tuh_configure(1, TUH_CFGID_RPI_PIO_USB_CONFIGURATION, &cfg);
  host_ready = tuh_init(1);
#endif
  state_dirty = true;
  if (!host_ready) log_line("Echec initialisation TinyUSB host\r\n");
  for (;;) tuh_task();
}

static float read_temperature_c(void) {
  adc_select_input(ADC_TEMPERATURE_CHANNEL_NUM);
  sleep_us(20);
  const float voltage = (float)adc_read() * 3.3f / 4095.0f;
  return 27.0f - (voltage - 0.706f) / 0.001721f;
}

#if DFU_WATCH_VBUS_SENSE
static float read_host_vbus_v(void) {
  adc_select_input(0); // GP26 / ADC0, derrière un diviseur 1:2 externe
  sleep_us(20);
  const float pin_voltage = (float)adc_read() * 3.3f / 4095.0f;
  return pin_voltage * 2.0f;
}
#endif

#if !DFU_WATCH_NATIVE_USB_HOST
static void print_status(void) {
  char line[128];
  snprintf(line, sizeof(line), "USB host %s; device %s; events=%u\r\n",
           host_ready ? "ready" : "error",
           device_connected ? "connected" : "waiting", usb_event_count);
  log_line(line);
  if (device_connected) {
    snprintf(line, sizeof(line), "address=%u VID:PID=%04X:%04X\r\n",
             device_addr, device_vid, device_pid);
    log_line(line);
    uint32_t seen_seconds = (to_ms_since_boot(get_absolute_time()) -
                             device_connected_since_ms) / 1000;
    snprintf(line, sizeof(line), "connected=%02lu:%02lu DFU-interface=%s\r\n",
             (unsigned long)((seen_seconds / 60) % 100),
             (unsigned long)(seen_seconds % 60), dfu_interface_found ? "yes" : "no");
    log_line(line);
    if (descriptor_ready) {
      snprintf(line, sizeof(line), "USB=%04X devclass=%02X EP0=%u configs=%u\r\n",
               device_bcd_usb, device_class, device_ep0_size, device_configurations);
      log_line(line);
      if (configuration_ready) {
        snprintf(line, sizeof(line), "config=%u bytes%s; interfaces=%u endpoints=%u\r\n",
                 configuration_length, configuration_truncated ? " (partial)" : "",
                 interface_count, endpoint_count);
        log_line(line);
        snprintf(line, sizeof(line), "interface0 class=%02X/%02X/%02X\r\n",
                 first_interface_class, first_interface_subclass, first_interface_protocol);
        log_line(line);
      }
    } else if (descriptor_failed) {
      log_line("Device descriptor read failed\r\n");
    } else {
      log_line("Device descriptor pending\r\n");
    }
    if (descriptor_ready && !configuration_ready) {
      log_line(descriptor_failed ? "Configuration descriptor read failed\r\n"
                                 : "Configuration descriptor pending\r\n");
    }
  }
  snprintf(line, sizeof(line), "OLED %s; die temperature %d C\r\n",
           oled_available ? "found" : "not found", (int)(read_temperature_c() + 0.5f));
  log_line(line);
#if DFU_WATCH_VBUS_SENSE
  snprintf(line, sizeof(line), "host VBUS %.2f V (sense GP26)\r\n", read_host_vbus_v());
  log_line(line);
#else
  log_line("host VBUS sense disabled (divider not configured)\r\n");
#endif
}
#endif

static void update_dashboard(uint8_t page, uint32_t uptime_ms) {
  char line1[22], line2[22], line3[22];
  if (page == 0) {
    const uint16_t vid = device_vid;
    const uint16_t pid = device_pid;
    if (!device_connected) {
      snprintf(line3, sizeof(line3), "EVENTS %03u", (unsigned)(usb_event_count % 1000));
      oled_show_status("J81 DFU WATCH", host_ready ? "HOST READY" : "HOST ERROR",
                       "WAITING DEVICE", line3);
    } else {
      snprintf(line2, sizeof(line2), "VID %04X PID %04X", vid, pid);
      uint32_t seconds = (to_ms_since_boot(get_absolute_time()) -
                          device_connected_since_ms) / 1000;
      snprintf(line3, sizeof(line3), "SEEN %02lu:%02lu",
               (unsigned long)((seconds / 60) % 100), (unsigned long)(seconds % 60));
      const char *desc_status = configuration_ready && dfu_interface_found
                                ? "DFU MODE DETECTED"
                                : configuration_ready ? "USB DEVICE ONLY"
                                : configuration_truncated ? "CONFIG PARTIAL"
                                : descriptor_failed ? "CONFIG ERROR" : "READING DESC";
      oled_show_status("J81 DFU WATCH", line2, line3, desc_status);
    }
  } else if (page == 1) {
    const uint32_t total_seconds = uptime_ms / 1000;
    const uint32_t hours = (total_seconds / 3600) % 100;
    const uint32_t minutes = (total_seconds / 60) % 60;
    const uint32_t seconds = total_seconds % 60;
    const float temp = read_temperature_c();
    snprintf(line1, sizeof(line1), "UP %02lu:%02lu:%02lu",
             (unsigned long)hours, (unsigned long)minutes, (unsigned long)seconds);
    snprintf(line2, sizeof(line2), "CPU %02dC", (int)(temp + 0.5f));
#if DFU_WATCH_VBUS_SENSE
    const float host_vbus = read_host_vbus_v();
    snprintf(line3, sizeof(line3), "VBUS %s",
             host_vbus >= 4.0f ? "5V PRESENT" : "LOW OR OFF");
#else
    snprintf(line3, sizeof(line3), "VBUS SENSE OFF");
#endif
    oled_show_status("BOARD HEALTH", line1, line2, line3);
  } else {
    if (descriptor_ready && configuration_ready) {
      snprintf(line1, sizeof(line1), "USB %02X-%02X",
               (unsigned)(device_bcd_usb >> 8), (unsigned)(device_bcd_usb & 0xff));
      snprintf(line2, sizeof(line2), "IF %02u EP %02u",
               interface_count, endpoint_count);
      if (dfu_interface_found) {
        snprintf(line3, sizeof(line3), "DFU IF %02u PROT 02", dfu_interface_number);
      } else {
        snprintf(line3, sizeof(line3), "CL %02X SB %02X",
                 first_interface_class, first_interface_subclass);
      }
      oled_show_status("USB DETAILS", line1, line2, line3);
    } else if (descriptor_ready) {
      snprintf(line1, sizeof(line1), "USB %02X-%02X",
               (unsigned)(device_bcd_usb >> 8), (unsigned)(device_bcd_usb & 0xff));
      oled_show_status("USB DETAILS", line1, "NO CONFIG DATA",
                       descriptor_failed ? "READ ERROR" : "READING CFG");
    } else {
      snprintf(line1, sizeof(line1), "EVENTS %03u", (unsigned)(usb_event_count % 1000));
      oled_show_status("USB DETAILS", "NO DESCRIPTOR", line1,
                       device_connected ? "ENUMERATING" : "WAITING USB");
    }
  }
}

#if !DFU_WATCH_NATIVE_USB_HOST
static void process_cdc_commands(void) {
  while (tud_cdc_available()) {
    char command;
    if (tud_cdc_read(&command, 1) != 1) return;
    if (command == '?' || command == 'h' || command == 'H') {
      log_line("Commands: ? help, s status (read-only DFU monitor)\r\n");
    } else if (command == 's' || command == 'S') {
      print_status();
    }
  }
}
#endif

int main(void) {
  set_sys_clock_khz(120000, true);
  status_led_init();
  status_led_set(STATUS_LED_WAITING);
  adc_init();
#if DFU_WATCH_VBUS_SENSE
  adc_gpio_init(26);
#endif
  adc_set_temp_sensor_enabled(true);
#if !DFU_WATCH_NATIVE_USB_HOST
  tud_init(0); // USB natif du Pico: console CDC vers l'ordinateur
#endif
  oled_available = oled_init();
  sleep_ms(100);
  multicore_launch_core1(usb_host_core1);
  uint32_t last_page = UINT32_MAX;
  uint32_t last_seen_second = UINT32_MAX;
  absolute_time_t last_render = get_absolute_time();
  bool last_connection = false;
  for (;;) {
#if !DFU_WATCH_NATIVE_USB_HOST
    tud_task();
    tud_cdc_write_flush();
    process_cdc_commands();
#endif

    const bool refresh_requested = state_dirty;
    if (refresh_requested) {
      state_dirty = false;
      status_led_set(!host_ready ? STATUS_LED_ERROR
                                 : device_connected
                                   ? configuration_ready && dfu_interface_found
                                     ? STATUS_LED_DFU : STATUS_LED_USB
                                   : STATUS_LED_WAITING);
      if (device_connected) {
        char line[96];
        snprintf(line, sizeof(line), "USB connected: address=%u VID:PID=%04X:%04X\r\n",
                 device_addr, device_vid, device_pid);
        log_line(line);
        log_line("Connection timer started; descriptor-only monitoring\r\n");
        if (descriptor_ready) {
          snprintf(line, sizeof(line), "USB=%04X devclass=%02X EP0=%u configs=%u\r\n",
                   device_bcd_usb, device_class, device_ep0_size, device_configurations);
          log_line(line);
        }
        if (configuration_ready) {
          snprintf(line, sizeof(line), "interfaces=%u endpoints=%u first=%02X/%02X/%02X\r\n",
                   interface_count, endpoint_count, first_interface_class,
                   first_interface_subclass, first_interface_protocol);
          log_line(line);
          if (dfu_interface_found) {
            snprintf(line, sizeof(line), "DFU interface detected: %u; no DFU requests sent\r\n",
                     dfu_interface_number);
            log_line(line);
          }
        }
      } else if (last_connection) {
        log_line("USB disconnected; DFU timer stopped\r\n");
      }
    }
    last_connection = device_connected;

    if (absolute_time_diff_us(last_render, get_absolute_time()) >= 500000) {
      last_render = get_absolute_time();
      const uint32_t uptime = to_ms_since_boot(last_render);
      const uint32_t page = (uptime / 4000) % 3;
      const uint32_t seen_second = device_connected
                                   ? (uptime - device_connected_since_ms) / 1000
                                   : UINT32_MAX;
      const bool timer_tick = page == 0 && device_connected &&
                              seen_second != last_seen_second;
      if (oled_available && (page != last_page || refresh_requested || timer_tick)) {
        update_dashboard((uint8_t)page, uptime);
        last_page = page;
        last_seen_second = seen_second;
      }
    }
  }
}
