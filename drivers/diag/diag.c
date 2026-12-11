#include <drivers.h>
#include <io.h>
void diag_put(u8 v){outb(0x80,v);}
u8 diag_get(void){return inb(0x80);}
