#include <drivers.h>
#include <io.h>
void pit_oneshot_us(u32 us){
    u32 d=(1193182u*us)/1000000u;
    if(d>0xFFFF)d=0xFFFF;
    outb(0x43,0x30);
    outb(0x40,d&0xFF);
    outb(0x40,(d>>8)&0xFF);
}
u16 pit_latch_read(void){
    outb(0x43,0x00);
    u8 lo=inb(0x40);
    u8 hi=inb(0x40);
    return ((u16)hi<<8)|lo;
}
