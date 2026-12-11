#include <drivers.h>
static u32 rol(u32 x,int n){return (x<<n)|(x>>(32-n));}
static void block(const u8*d,u32*st){
    u32 w[80];
    for(int i=0;i<16;i++)w[i]=((u32)d[i*4]<<24)|((u32)d[i*4+1]<<16)|((u32)d[i*4+2]<<8)|d[i*4+3];
    for(int i=16;i<80;i++)w[i]=rol(w[i-3]^w[i-8]^w[i-14]^w[i-16],1);
    u32 a=st[0],b=st[1],c=st[2],dd=st[3],e=st[4];
    for(int i=0;i<80;i++){
        u32 f,k;
        if(i<20){f=(b&c)|((~b)&dd);k=0x5A827999;}
        else if(i<40){f=b^c^dd;k=0x6ED9EBA1;}
        else if(i<60){f=(b&c)|(b&dd)|(c&dd);k=0x8F1BBCDC;}
        else{f=b^c^dd;k=0xCA62C1D6;}
        u32 t=rol(a,5)+f+e+k+w[i];
        e=dd; dd=c; c=rol(b,30); b=a; a=t;
    }
    st[0]+=a; st[1]+=b; st[2]+=c; st[3]+=dd; st[4]+=e;
}
void sha1(const u8*d,u32 n,u8*out){
    u32 st[5]={0x67452301,0xEFCDAB89,0x98BADCFE,0x10325476,0xC3D2E1F0};
    u32 i=0;
    for(;i+64<=n;i+=64)block(d+i,st);
    u8 tmp[128]={0};
    u32 rem=n-i;
    for(u32 j=0;j<rem;j++)tmp[j]=d[i+j];
    tmp[rem]=0x80;
    u32 total=(rem>=56)?128:64;
    u64 bits=(u64)n*8;
    for(int j=0;j<8;j++)tmp[total-1-j]=(bits>>(j*8))&0xFF;
    block(tmp,st);
    if(total==128)block(tmp+64,st);
    for(int j=0;j<5;j++){out[j*4]=st[j]>>24;out[j*4+1]=st[j]>>16;out[j*4+2]=st[j]>>8;out[j*4+3]=st[j];}
}
