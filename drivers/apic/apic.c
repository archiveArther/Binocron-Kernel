#include <drivers.h>
#include <io.h>
#define LAPIC_BASE 0xFEE00000
static volatile u32*lapic=(volatile u32*)LAPIC_BASE;
static int present=0;
void lapic_init(void){
    u32 a,b,c,d;
    __asm__ volatile("cpuid":"=a"(a),"=b"(b),"=c"(c),"=d"(d):"a"(1));
    if(!(d&(1u<<9)))return;
    lapic[0xF0/4]=0x1FF;
    present=1;
}
void lapic_eoi(void){lapic[0xB0/4]=0;}
int lapic_present(void){return present;}
u32 lapic_id(void){return lapic[0x20/4]>>24;}
