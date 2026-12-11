#include <drivers.h>
#include <io.h>
static u16 bases[3]={0x378,0x278,0x3BC};
static int present=0;
void parallel_init(void){
    for(int i=0;i<3;i++){
        u8 s=inb(bases[i]+1);
        if(s!=0xFF&&s!=0x00){present=1;return;}
    }
}
void parallel_write(u8 b){outb(0x378,b);outb(0x37A,inb(0x37A)|0x01);outb(0x37A,inb(0x37A)&~0x01);}
u8 parallel_read(void){return inb(0x379);}
int parallel_present(void){return present;}
