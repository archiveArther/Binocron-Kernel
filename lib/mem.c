#include <types.h>
#include <mem.h>
static u8 heap[8*1024*1024] __attribute__((aligned(4096))); 
static size_t off=0;
void*kmalloc(size_t n){n=(n+15)&~15;if(off+n>sizeof(heap))return NULL;void*p=&heap[off];off+=n;return p;}
void kfree(void*p){(void)p;}
size_t heap_used(void){return off;}
