#include <drivers.h>
#include <io.h>
static u32 abar=0;
static int present=0;
void ahci_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
        u32 c=inl(0xCFC);
        if(((c>>24)&0xFF)==0x01&&((c>>16)&0xFF)==0x06){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x24);
            abar=inl(0xCFC)&~0x7FF;
            present=1;
            return;
        }
    }
}
int ahci_present(void){return present;}
u32 ahci_abar(void){return abar;}
