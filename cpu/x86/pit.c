#include "pit.h"
#include <io.h>
static volatile u64 ticks=0;
void pit_init(u32 hz){u32 d=1193182/hz;outb(0x43,0x36);outb(0x40,d&0xFF);outb(0x40,(d>>8)&0xFF);}
u64 timer_ticks(void){return ticks;}
void sleep_ms(u32 ms){u64 t=ticks+ms;while(ticks<t)hlt();}
void pit_tick(void){ticks++;}
