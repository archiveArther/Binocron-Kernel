#include <drivers.h>
#include <io.h>
#include <pit.h>
static u32 cur_hz=0;
void pcspk_tone(u32 hz){
    if(!hz){outb(0x61,inb(0x61)&~3);cur_hz=0;return;}
    u32 d=1193182/hz;
    outb(0x43,0xB6); outb(0x42,d&0xFF); outb(0x42,(d>>8)&0xFF);
    outb(0x61,inb(0x61)|3);
    cur_hz=hz;
}
void pcspk_off(void){pcspk_tone(0);}
u32 pcspk_freq(void){return cur_hz;}
