#include <drivers.h>
#include <io.h>
u8 cmos_raw(u8 reg){outb(0x70,reg);return inb(0x71);}
void cmos_write(u8 reg,u8 v){outb(0x70,reg);outb(0x71,v);}
u8 cmos_bcd(u8 v){return (v&0x0F)+((v>>4)*10);}
