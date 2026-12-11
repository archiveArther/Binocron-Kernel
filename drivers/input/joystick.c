#include <drivers.h>
#include <io.h>
static u32 axis[2]={0,0};
static u8 btns=0;
void joystick_poll(void){
    outb(0x201,0xFF);
    for(volatile int i=0;i<10;i++){}
    u32 ax=0,ay=0;
    while(inb(0x201)&1){ax++;}
    while(inb(0x201)&2){ay++;}
    axis[0]=ax; axis[1]=ay; btns=inb(0x201)>>4;
}
u32 joystick_x(void){return axis[0];}
u32 joystick_y(void){return axis[1];}
u8 joystick_buttons(void){return btns;}
