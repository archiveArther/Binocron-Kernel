#ifndef _STRING_H
#define _STRING_H
#include <types.h>
void*memset(void*d,int c,size_t n); void*memcpy(void*d,const void*s,size_t n);
int strcmp(const char*a,const char*b); int memcmp(const void*a,const void*b,size_t n); size_t strlen(const char*s);
#endif
