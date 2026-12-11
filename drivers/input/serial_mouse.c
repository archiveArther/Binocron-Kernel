#include <drivers.h>
#include <io.h>
#define COM2 0x2F8
static int smx=40,smy=12;
static int state=0;
static u8 buf[3];
void serial_mouse_init(void){
    outb(COM2+1,0); outb(COM2+3,0x80); outb(COM2+0,12); outb(COM2+1,0);
    outb(COM2+3,0x03); outb(COM2+2,0xC7); outb(COM2+4,0x0B);
    outb(COM2+4,0x08);
    outb(COM2+0,0x4D); outb(COM2+0,0x3D); outb(COM2+0,0x53);
    outb(COM2+0,0x45); outb(COM2+0,0x31);
}
void serial_mouse_poll(void){
    while(inb(COM2+5)&1){
        u8 b=inb(COM2+0);
        if(state==0&&!(b&0x40))continue;
        buf[state++]=b;
        if(state==3){
            state=0;
            if(!(buf[0]&0x20))continue;
            smx+=(i8)((buf[0]&0x03)<<6)|(buf[1]&0x3F);
            smy+=(i8)(((buf[0]&0x0C)<<4)|(buf[2]&0x3F));
            if(smx<0){smx=0;}
            if(smx>=80){smx=79;}
            if(smy<0){smy=0;}
            if(smy>=25){smy=24;}
        }
    }
}
int serial_mouse_x(void){return smx;}
int serial_mouse_y(void){return smy;}
