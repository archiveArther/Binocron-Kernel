#include <drivers.h>
#include <drivers2.h>
#include <io.h>
#define IOAPIC_BASE 0xFEC00000
static volatile u32*io=(volatile u32*)IOAPIC_BASE;
static int present=0;
void ioapic_init(void){
    u32 v = io[0];
    if (v != 0xFFFFFFFF) present = 1;
}
void ioapic_write(u8 reg,u32 v){
    io[0]=reg;
    io[1]=v;
}
u32 ioapic_read(u8 reg){
    io[0]=reg;
    return io[1];
}
int ioapic_present(void){return present;}
