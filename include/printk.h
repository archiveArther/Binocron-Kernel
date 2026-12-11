#ifndef _PRINTK_H
#define _PRINTK_H
#include <types.h>
void printk(const char*fmt,...);
void panic(const char*msg);
#endif
