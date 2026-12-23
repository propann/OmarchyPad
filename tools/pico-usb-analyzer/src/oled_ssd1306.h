#ifndef OLED_SSD1306_H
#define OLED_SSD1306_H

#include <stdbool.h>

bool oled_init(void);
void oled_show_status(const char *line0, const char *line1,
                      const char *line2, const char *line3);

#endif
