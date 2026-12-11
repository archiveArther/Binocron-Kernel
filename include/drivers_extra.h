#ifndef _DRIVERS_EXTRA_H
#define _DRIVERS_EXTRA_H
#include <types.h>
void rtc_alarm_set(u8 h,u8 m,u8 s); void rtc_alarm_clear(void);
u64 hpet_read(void); void hpet_delay_us(u32 us);
void ac97_init(void); int ac97_ok(void);
void pcspk_tone(u32 hz); void pcspk_off(void); u32 pcspk_freq(void);
void serial_mouse_init(void); void serial_mouse_poll(void);
int serial_mouse_x(void); int serial_mouse_y(void);
void joystick_poll(void); u32 joystick_x(void); u32 joystick_y(void); u8 joystick_buttons(void);
void e1000_init(void); int e1000_ok(void); u32 e1000_mmio(void);
void lo_send(const void*d,u32 n); u32 lo_recv(void*out); u32 lo_len(void);
void ne2000_init(void); int ne2000_ok(void); u16 ne2000_base(void);
void rtl8139_init(void); int rtl8139_ok(void); u32 rtl8139_mmio(void);
int ramdisk_read(u32 lba,void*buf); int ramdisk_write(u32 lba,const void*buf); u32 ramdisk_sectors(void);
void floppy_motor(int on); int floppy_read(u8 cyl,u8 head,u8 sec,u8*out); int floppy_motor_state(void);
void tty_put(char c); int tty_get(void); u32 tty_count(void);
u8 cmos_raw(u8 reg); void cmos_write(u8 reg,u8 v); u8 cmos_bcd(u8 v);
void pit_oneshot_us(u32 us); u16 pit_latch_read(void);
void nmi_enable(void); void nmi_disable(void);
u32 crc32(const u8*p,u32 n); u32 adler32(const u8*p,u32 n);
void sha1(const u8*d,u32 n,u8*out);
#endif
