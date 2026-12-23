cmake_minimum_required(VERSION 3.13)
set(PICO_BOARD waveshare_rp2040_zero CACHE STRING "Pico SDK board target" FORCE)
include($ENV{PICO_SDK_PATH}/external/pico_sdk_import.cmake)

project(pico_usb_analyzer C CXX ASM)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
pico_sdk_init()

option(DFU_WATCH_NATIVE_USB_HOST "Use the native USB-C port as host; disables CDC console" OFF)
option(DFU_WATCH_VBUS_SENSE "Enable GP26 VBUS divider measurement (requires wiring)" OFF)

add_subdirectory($ENV{PICO_PIO_USB_PATH} pico_pio_usb)
add_executable(pico_usb_analyzer
  src/main.c
  src/oled_ssd1306.c
  src/status_led.c
  src/usb_descriptors.c
  $ENV{PICO_SDK_PATH}/lib/tinyusb/src/portable/raspberrypi/pio_usb/hcd_pio_usb.c
)
pico_generate_pio_header(pico_usb_analyzer ${CMAKE_CURRENT_LIST_DIR}/src/ws2812.pio)
target_include_directories(pico_usb_analyzer PRIVATE ${CMAKE_CURRENT_LIST_DIR}/src)
target_link_libraries(pico_usb_analyzer PRIVATE pico_stdlib pico_multicore pico_pio_usb hardware_adc hardware_i2c hardware_pio tinyusb_device tinyusb_host)
target_compile_definitions(pico_usb_analyzer PRIVATE PIO_USB_USE_TINYUSB)
if(DFU_WATCH_NATIVE_USB_HOST)
  target_compile_definitions(pico_usb_analyzer PRIVATE DFU_WATCH_NATIVE_USB_HOST=1)
else()
  target_compile_definitions(pico_usb_analyzer PRIVATE DFU_WATCH_NATIVE_USB_HOST=0)
endif()
if(DFU_WATCH_VBUS_SENSE)
  target_compile_definitions(pico_usb_analyzer PRIVATE DFU_WATCH_VBUS_SENSE=1)
else()
  target_compile_definitions(pico_usb_analyzer PRIVATE DFU_WATCH_VBUS_SENSE=0)
endif()
target_compile_options(pico_usb_analyzer PRIVATE -Wall -Wextra -Werror)
pico_enable_stdio_uart(pico_usb_analyzer 0)
pico_enable_stdio_usb(pico_usb_analyzer 0)
pico_add_extra_outputs(pico_usb_analyzer)
