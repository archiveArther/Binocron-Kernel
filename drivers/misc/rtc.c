#include <drivers.h>
#include <io.h>
static u8 r(u8 a){outb(0x70,a);return inb(0x71);}
static u8 b(u8 v){return (v&0x0F)+((v>>4)*10);}
void rtc_read(u8*h,u8*m,u8*s){*s=b(r(0));*m=b(r(2));*h=b(r(4));}
