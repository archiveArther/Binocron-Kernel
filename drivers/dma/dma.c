#include <drivers.h>
#include <io.h>
void dma_mask(u8 ch,int mask){
    u8 port=(ch<4)?0x0A:0xD4;
    u8 bit=ch&3;
    if(mask)outb(port,bit|4); else outb(port,bit);
}
void dma_reset(void){
    outb(0x0D,0xFF);
    outb(0xD8,0xFF);
    outb(0xDA,0xFF);
    outb(0xDC,0xFF);
}
void dma_set_addr(u8 ch,u32 addr){
    u8 port=(ch<4)?0x00:0xC0;
    u8 page=(ch<4)?0x87:0x8B;
    outb(page,(addr>>16)&0xFF);
    outb(port+((ch&3)<<1),addr&0xFF);
    outb(port+((ch&3)<<1),(addr>>8)&0xFF);
}
u8 dma_read(u8 ch){u8 port=(ch<4)?0x08:0xD0;return inb(port+(ch&3));}
void dma_write(u8 ch,u8 v){u8 port=(ch<4)?0x08:0xD0;outb(port+(ch&3),v);}
