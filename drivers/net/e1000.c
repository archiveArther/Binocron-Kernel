#include <drivers.h>
#include <io.h>
static u32 mmio=0;
static int present=0;
void e1000_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        if((v&0xFFFF)==0x8086){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
            u32 c=inl(0xCFC);
            if(((c>>24)&0xFF)==0x02){
                outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
                mmio=inl(0xCFC)&~0xF;
                present=1;
                return;
            }
        }
    }
}
int e1000_ok(void){return present;}
u32 e1000_mmio(void){return mmio;}
