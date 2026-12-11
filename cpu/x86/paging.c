#include "paging.h"
#include <io.h>
#include <printk.h>
#include <mem.h>
#define PD_ENTRIES 1024
#define PT_ENTRIES 1024
#define PAGE_SIZE  4096
static u32 pd[PD_ENTRIES] __attribute__((aligned(4096)));
static volatile u32 last_fault=0;
void paging_init(void){
    for(int i=0;i<PD_ENTRIES;i++)pd[i]=0;
    for(int i=0;i<32;i++){
        u32* pt = (u32*)kmalloc(PAGE_SIZE);
        u32 aligned = ((u32)pt + 0xFFF) & ~0xFFF; 
        for(int j=0;j<PT_ENTRIES;j++){
            pt[j]=((i*PT_ENTRIES+j)*PAGE_SIZE)|PG_PRESENT|PG_WRITE;
        }
        pd[i]=aligned|PG_PRESENT|PG_WRITE;
    }
    __asm__ volatile("mov %0,%%cr3"::"r"((u32)pd));
    u32 cr0;
    __asm__ volatile("mov %%cr0,%0":"=r"(cr0));
    cr0|=0x80000000u;
    __asm__ volatile("mov %0,%%cr0"::"r"(cr0));
}
void* paging_map(u32 virt,u32 phys,u32 flags){
    u32 pdi=(virt>>22)&0x3FF;
    u32 pti=(virt>>12)&0x3FF;
    if(!(pd[pdi]&PG_PRESENT)){
        u32 raw = (u32)kmalloc(PAGE_SIZE + PAGE_SIZE); 
        u32 aligned = (raw + 0xFFF) & ~0xFFF;
        u32*pt=(u32*)aligned;
        for(int i=0;i<PT_ENTRIES;i++)pt[i]=0;
        pd[pdi]=aligned|PG_PRESENT|PG_WRITE|(flags&PG_USER);
    }
    u32*pt=(u32*)(pd[pdi]&~0xFFF);
    pt[pti]=(phys&~0xFFF)|(flags&0xFFF)|PG_PRESENT;
    __asm__ volatile("invlpg (%0)"::"r"(virt):"memory");
    return (void*)virt;
}
u32 paging_virt_to_phys(u32 virt){
    u32 pdi=(virt>>22)&0x3FF;
    if(!(pd[pdi]&PG_PRESENT))return 0xFFFFFFFF;
    u32*pt=(u32*)(pd[pdi]&~0xFFF);
    u32 pti=(virt>>12)&0x3FF;
    if(!(pt[pti]&PG_PRESENT))return 0xFFFFFFFF;
    return (pt[pti]&~0xFFF)|(virt&0xFFF);
}
void paging_fault(u32 addr){
    last_fault=addr;
    printk("\nPAGE FAULT at %x\n",addr);
    panic("page fault");
}
u32 paging_fault_addr(void){return last_fault;}
u32 paging_pd_phys(void){return (u32)pd;}
