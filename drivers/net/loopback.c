#include <drivers.h>
#include <string.h>
static u8 buf[1514];
static u32 len=0;
void lo_send(const void*d,u32 n){
    if(n>1514)n=1514;
    memcpy(buf,d,n); len=n;
}
u32 lo_recv(void*out){
    memcpy(out,buf,len); return len;
}
u32 lo_len(void){return len;}
