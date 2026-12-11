#include <drivers.h>
#include <io.h>
static int motor_on=0;
void floppy_motor(int on){
    if(on){outb(0x3F2,0x1C);motor_on=1;}
    else{outb(0x3F2,0x0C);motor_on=0;}
}
int floppy_read(u8 cyl,u8 head,u8 sec,u8*out){
    floppy_motor(1);
    outb(0x3F5,0x0F); outb(0x3F5,0x08);
    outb(0x3F5,cyl); outb(0x3F5,head); outb(0x3F5,sec);
    outb(0x3F5,2); outb(0x3F5,0x12); outb(0x3F5,0x1B); outb(0x3F5,0xFF);
    for(int i=0;i<100000;i++){u8 st=inb(0x3F5);if((st&0xC0)==0xC0)break;if(st&0x80)return 0;}
    for(int i=0;i<512;i++)out[i]=inb(0x3F5);
    return 1;
}
int floppy_motor_state(void){return motor_on;}
