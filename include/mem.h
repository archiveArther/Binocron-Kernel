#ifndef _MEM_H
#define _MEM_H
#include <types.h>
void*kmalloc(size_t n); void kfree(void*p); size_t heap_used(void);
#endif
