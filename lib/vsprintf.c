#include <types.h>
#include <string.h>
int vsnprintf(char*buf,size_t n,const char*fmt,__builtin_va_list ap){
    size_t i=0;
    while(*fmt&&i+1<n){
        if(*fmt=='%'&&fmt[1]){
            fmt++;
            if(*fmt=='s'){char*s=__builtin_va_arg(ap,char*);while(*s&&i+1<n)buf[i++]=*s++;}
            else if(*fmt=='d'){int v=__builtin_va_arg(ap,int);char t[12];int j=0;if(v<0){buf[i++]='-';v=-v;}if(!v)t[j++]='0';while(v){t[j++]='0'+v%10;v/=10;}while(j&&i+1<n)buf[i++]=t[--j];}
            else if(*fmt=='x'){u32 v=__builtin_va_arg(ap,u32);const char*h="0123456789ABCDEF";int sh=28;int st=0;for(;sh>=0;sh-=4){u8 d=(v>>sh)&0xF;if(d||st||sh==0){buf[i++]=h[d];st=1;}}}
            else if(*fmt=='c'){buf[i++]=__builtin_va_arg(ap,int);}
            else buf[i++]=*fmt;
        } else buf[i++]=*fmt;
        fmt++;
    }
    buf[i]=0; return i;
}
