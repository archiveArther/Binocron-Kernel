#include <drivers.h>
u64 tsc_read(void){u32 lo,hi;__asm__ volatile("rdtsc":"=a"(lo),"=d"(hi));return ((u64)hi<<32)|lo;}
void tsc_wait(u64 cycles){u64 start=tsc_read();while(tsc_read()-start<cycles){}}
