#ifndef _PAGING_H
#define _PAGING_H
#include <types.h>
void paging_init(void);
void* paging_map(u32 virt,u32 phys,u32 flags);
u32 paging_virt_to_phys(u32 virt);
void paging_fault(u32 addr);
u32 paging_fault_addr(void);
u32 paging_pd_phys(void);
#define PG_PRESENT 0x1
#define PG_WRITE   0x2
#define PG_USER    0x4
#endif
