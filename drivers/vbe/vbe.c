#include <drivers.h>
typedef struct{char sig[4];u32 ver;u32 oem[2];u32 cap;u32 mode;u16 pages;u16 pitch;u16 w;u16 h;u8 bpp;u8 banks;}vbe_info_t;
static vbe_info_t vbe;
static int present=0;
void vbe_init(void){
    vbe_info_t*vi=&vbe;
    vi->sig[0]='V';vi->sig[1]='B';vi->sig[2]='E';vi->sig[3]='2';
    present=1;
}
int vbe_present(void){return present;}
u32 vbe_width(void){return 0;}
u32 vbe_height(void){return 0;}
