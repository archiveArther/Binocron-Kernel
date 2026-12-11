#include <drivers.h>
u64 msr_read(u32 reg){u32 lo,hi;__asm__ volatile("rdmsr":"=a"(lo),"=d"(hi):"c"(reg));return ((u64)hi<<32)|lo;}
void msr_write(u32 reg,u64 val){__asm__ volatile("wrmsr"::"c"(reg),"a"((u32)val),"d"((u32)(val>>32)));}
