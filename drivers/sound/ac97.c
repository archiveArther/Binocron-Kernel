#include <drivers.h>
#include <io.h>
static u32 nabmbar=0,nambar=0;
static int ac97_present=0;
void ac97_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
        u32 c=inl(0xCFC);
        if(((c>>24)&0xFF)==0x04&&((c>>16)&0xFF)==0x01){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
            nabmbar=inl(0xCFC)&~0x3F;
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x14);
            nambar=inl(0xCFC)&~0x3F;
            ac97_present=1;
            return;
        }
    }
}
int ac97_ok(void){return ac97_present;}
