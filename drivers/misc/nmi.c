#include <drivers.h>
#include <io.h>
void nmi_enable(void){outb(0x70,inb(0x71)&0x7F);}
void nmi_disable(void){outb(0x70,inb(0x71)|0x80);}
