#include <drivers.h>
u32 crc32(const u8*p,u32 n){
    u32 c=0xFFFFFFFF;
    for(u32 i=0;i<n;i++){
        c^=p[i];
        for(int k=0;k<8;k++)c=(c>>1)^(0xEDB88320u&(0u-(c&1)));
    }
    return ~c;
}
u32 adler32(const u8*p,u32 n){
    u32 a=1,b=0;
    for(u32 i=0;i<n;i++){a=(a+p[i])%65521;b=(b+a)%65521;}
    return (b<<16)|a;
}
