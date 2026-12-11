#include <drivers.h>
#include <io.h>
#define HPET_BASE 0xFED00000
static volatile u32*hpet=(volatile u32*)HPET_BASE;
u64 hpet_read(void){
    u32 hi1,lo,hi2;
    do{hi1=hpet[0x1F4/4];lo=hpet[0x1F0/4];hi2=hpet[0x1F4/4];}while(hi1!=hi2);
    return ((u64)hi1<<32)|lo;
}
void hpet_delay_us(u32 us){
    u64 start=hpet_read();
    u64 cap=hpet[0/4];
    u32 period=cap>>32;
    u64 ticks=(u64)us*1000000000ULL/(period?period:1)/1000000ULL;
    while(hpet_read()-start<ticks){}
}
