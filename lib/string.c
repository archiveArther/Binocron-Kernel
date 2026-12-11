#include <string.h>
void*memset(void*d,int c,size_t n){u8*p=d;while(n--)*p++=c;return d;}
void*memcpy(void*d,const void*s,size_t n){u8*a=d;const u8*b=s;while(n--)*a++=*b++;return d;}
int strcmp(const char*a,const char*b){while(*a&&*a==*b){a++;b++;}return*(u8*)a-*(u8*)b;}
size_t strlen(const char*s){size_t n=0;while(*s++)n++;return n;}
int memcmp(const void*a,const void*b,size_t n){const u8*p=a;const u8*q=b;while(n--){if(*p!=*q)return *p-*q;p++;q++;}return 0;}
