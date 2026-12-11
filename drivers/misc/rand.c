#include <drivers.h>
u32 rand32(void){
    u32 r=0;
    u32 a,b,c,d;
    __asm__ volatile("cpuid":"=a"(a),"=b"(b),"=c"(c),"=d"(d):"a"(1));
    if(c & (1u<<30)){
        u8 ok=0;
        __asm__ volatile("rdrand %0; setc %1":"=r"(r),"=qm"(ok));
        if(ok)return r;
    }
    static u32 s=0x12345678;
    s^=s<<13; s^=s>>17; s^=s<<5;
    return s;
}
