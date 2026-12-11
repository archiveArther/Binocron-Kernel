#include <drivers.h>
#include <io.h>
static int mx=40,my=12;
static int cyc=0;
static u8 pkt[3];
void mouse_init(void){
    outb(0x64,0xA8); outb(0x64,0x20); io_wait();
    u8 st=inb(0x60)|2; outb(0x64,0x60); io_wait(); outb(0x60,st);
    outb(0x64,0xD4); outb(0x60,0xF4); io_wait(); inb(0x60);
}
void mouse_irq(void){
    u8 b=inb(0x60);
    pkt[cyc++]=b;
    if(cyc==3){
        cyc=0;
        if(!(pkt[0]&0x08))return;
        mx+=(i8)pkt[1];
        my-=(i8)pkt[2];
        if(mx<0)mx=0;
        if(mx>=80)mx=79;
        if(my<0)my=0;
        if(my>=25)my=24;
    }
}
int mouse_x(void){return mx;}
int mouse_y(void){return my;}
