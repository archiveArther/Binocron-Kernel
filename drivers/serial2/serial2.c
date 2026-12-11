#include <drivers.h>
#include <io.h>
#define COM2 0x2F8
static int present=0;
void serial2_init(void){
    outb(COM2+1,0);
    outb(COM2+3,0x80); outb(COM2+0,1); outb(COM2+1,0);
    outb(COM2+3,0x03); outb(COM2+2,0xC7); outb(COM2+4,0x0B);
    outb(COM2+4,0x1E);
    outb(COM2+4,0x0E);
    present=1;
}
void serial2_putc(char c){while(!(inb(COM2+5)&0x20));outb(COM2,c);}
char serial2_getc(void){while(!(inb(COM2+5)&1));return inb(COM2);}
int serial2_present(void){return present;}
