#include <drivers.h>
#include <io.h>
static const char map[128]={0,27,'1','2','3','4','5','6','7','8','9','0','-','=','\b','\t','q','w','e','r','t','y','u','i','o','p','[',']','\n',0,'a','s','d','f','g','h','j','k','l',';','\'','`',0,'\\','z','x','c','v','b','n','m',',','.','/',0,'*',0,' '};
static volatile char last=0;
void keyboard_init(void){while(inb(0x64)&1)inb(0x60);}
void keyboard_irq(void){u8 s=inb(0x60);if(s<128)last=map[s];}
char keyboard_getc(void){char c=last;last=0;return c;}
