#include <drivers.h>
#include <io.h>
static u16 base=0;
static int present=0;
void ne2000_init(void){
    u16 probes[]={0x300,0x280,0x320,0x340,0x360};
    for(int i=0;i<5;i++){
        outb(probes[i]+0x1F,0x21);
        outb(probes[i]+0x0E,0x49);
        if(inb(probes[i]+0x0E)==0x49){base=probes[i];present=1;return;}
    }
}
int ne2000_ok(void){return present;}
u16 ne2000_base(void){return base;}
