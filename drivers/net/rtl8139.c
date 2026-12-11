#include <drivers.h>
#include <io.h>
static u32 mmio=0;
static int present=0;
void rtl8139_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0x10EC&&((v>>16)&0xFFFF)==0x8139){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
            mmio=inl(0xCFC)&~0xF;
            present=1;
            return;
        }
    }
}
int rtl8139_ok(void){return present;}
u32 rtl8139_mmio(void){return mmio;}
