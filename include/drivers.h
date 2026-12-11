#ifndef _DRIVERS_H
#define _DRIVERS_H
#include <types.h>
void vga_init(void); void vga_putc(char c); void vga_clear(void);
void serial_init(void); void serial_putc(char c);
void keyboard_init(void); char keyboard_getc(void);
void mouse_init(void); int mouse_x(void); int mouse_y(void);
int ata_read_sector(u32 lba,void*buf);
void rtc_read(u8*h,u8*m,u8*s);
void pci_scan(void); int pci_count(void);
void speaker_beep(u32 hz,u32 ms);
u32 rand32(void);
#endif
