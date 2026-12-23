/* TinyUSB example-derived USB CDC descriptors, MIT License.
 * Copyright (c) 2019 Ha Thach (tinyusb.org), sekigon-gonnoc.
 */
#include <string.h>
#include "tusb.h"

#ifndef DFU_WATCH_NATIVE_USB_HOST
#define DFU_WATCH_NATIVE_USB_HOST 0
#endif

#if !DFU_WATCH_NATIVE_USB_HOST

#define USB_VID  0xCafe
#define USB_PID  0x4011
#define USB_BCD  0x0200

static const tusb_desc_device_t device_descriptor = {
  .bLength = sizeof(tusb_desc_device_t),
  .bDescriptorType = TUSB_DESC_DEVICE,
  .bcdUSB = USB_BCD,
  .bDeviceClass = TUSB_CLASS_MISC,
  .bDeviceSubClass = MISC_SUBCLASS_COMMON,
  .bDeviceProtocol = MISC_PROTOCOL_IAD,
  .bMaxPacketSize0 = CFG_TUD_ENDPOINT0_SIZE,
  .idVendor = USB_VID,
  .idProduct = USB_PID,
  .bcdDevice = 0x0100,
  .iManufacturer = 1,
  .iProduct = 2,
  .iSerialNumber = 0,
  .bNumConfigurations = 1
};

uint8_t const *tud_descriptor_device_cb(void) {
  return (uint8_t const *)&device_descriptor;
}

enum { ITF_CDC = 0, ITF_CDC_DATA, ITF_TOTAL };
#define EP_CDC_NOTIF 0x81
#define EP_CDC_OUT   0x02
#define EP_CDC_IN    0x82
#define CONFIG_LEN (TUD_CONFIG_DESC_LEN + TUD_CDC_DESC_LEN)

static const uint8_t configuration_descriptor[] = {
  TUD_CONFIG_DESCRIPTOR(1, ITF_TOTAL, 0, CONFIG_LEN, 0x00, 100),
  TUD_CDC_DESCRIPTOR(ITF_CDC, 3, EP_CDC_NOTIF, 8, EP_CDC_OUT, EP_CDC_IN, 64)
};

uint8_t const *tud_descriptor_configuration_cb(uint8_t index) {
  (void)index;
  return configuration_descriptor;
}

static const char *const strings[] = {
  (const char[]){0x09, 0x04},
  "OmarchyPad",
  "Pico USB Analyzer",
  "CDC console"
};
static uint16_t string_descriptor[32];

uint16_t const *tud_descriptor_string_cb(uint8_t index, uint16_t langid) {
  (void)langid;
  if (index == 0) {
    memcpy(&string_descriptor[1], strings[0], 2);
    string_descriptor[0] = (TUSB_DESC_STRING << 8) | 4;
    return string_descriptor;
  }
  if (index >= sizeof(strings) / sizeof(strings[0])) return NULL;
  const char *str = strings[index];
  size_t count = strlen(str);
  if (count > 31) count = 31;
  for (size_t i = 0; i < count; ++i) string_descriptor[1 + i] = (uint8_t)str[i];
  string_descriptor[0] = (TUSB_DESC_STRING << 8) | (2 * count + 2);
  return string_descriptor;
}
#endif
