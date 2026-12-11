#include <drivers.h>
#include <io.h>
#define ATA 0x1F0
static int wait(void){for(int i=0;i<100000;i++){u8 s=inb(ATA+7);if(!(s&0x80)){if(s&0x08)return 1;if(s&0x01)return 0;}}return 0;}
int ata_read_sector(u32 lba,void*buf){
    outb(ATA+6,0xE0|((lba>>24)&0xF));
    outb(ATA+2,0); outb(ATA+3,lba&0xFF); outb(ATA+4,(lba>>8)&0xFF); outb(ATA+5,(lba>>16)&0xFF);
    outb(ATA+7,0x20);
    if(!wait())return 0;
    u8*p=buf; for(int i=0;i<256;i++){u16 w=inw(ATA);p[i*2]=w&0xFF;p[i*2+1]=w>>8;}
    return 1;
}
