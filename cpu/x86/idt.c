#include "idt.h"
#include <io.h>
#include <printk.h>
#include <paging.h>
struct idt_entry{u16 lo;u16 sel;u8 zero;u8 flags;u16 hi;}__attribute__((packed));
struct idt_ptr{u16 lim;u32 base;}__attribute__((packed));
static struct idt_entry idt[256];
static struct idt_ptr ip;
void idt_set_gate(int n,u32 base,u16 sel,u8 flags){
    idt[n].lo=base&0xFFFF; idt[n].sel=sel; idt[n].zero=0; idt[n].flags=flags; idt[n].hi=(base>>16)&0xFFFF;
}
extern void isr0(); extern void isr1(); extern void isr12(); extern void isr14();
extern void isr32(); extern void isr33(); extern void isr44();
extern void isr_pf();
void idt_init(void){
    for(int i=0;i<256;i++)idt_set_gate(i,(u32)isr0,0x08,0x8E);
    idt_set_gate(0,(u32)isr0,0x08,0x8E); idt_set_gate(1,(u32)isr1,0x08,0x8E);
    idt_set_gate(12,(u32)isr12,0x08,0x8E); idt_set_gate(14,(u32)isr_pf,0x08,0x8E);
    idt_set_gate(32,(u32)isr32,0x08,0x8E); idt_set_gate(33,(u32)isr33,0x08,0x8E);
    idt_set_gate(44,(u32)isr44,0x08,0x8E);
    ip.lim=sizeof(idt)-1; ip.base=(u32)&idt;
    __asm__ volatile("lidt %0"::"m"(ip));
}
__asm__(
".text\n.globl isr0,isr1,isr12,isr14,isr32,isr33,isr44,isr_pf\n"
"isr0: pusha; push $0; call isr_dispatch; add $4,%esp; popa; iret\n"
"isr1: pusha; push $1; call isr_dispatch; add $4,%esp; popa; iret\n"
"isr12:pusha; push $12;call isr_dispatch; add $4,%esp; popa; iret\n"
"isr14:pusha; push $14;call isr_dispatch; add $4,%esp; popa; iret\n"
"isr_pf: pusha; mov %cr2,%eax; push %eax; call paging_fault; add $4,%esp; popa; add $4,%esp; iret\n"
"isr32:pusha; push $32;call isr_dispatch; add $4,%esp; popa; iret\n"
"isr33:pusha; push $33;call isr_dispatch; add $4,%esp; popa; iret\n"
"isr44:pusha; push $44;call isr_dispatch; add $4,%esp; popa; iret\n"
);
void isr_dispatch(int n){
    if(n>=32&&n<48){
        if(n==32){extern void pit_tick(void); pit_tick();}
        if(n==33){extern void keyboard_irq(void); keyboard_irq();}
        if(n==44){extern void mouse_irq(void); mouse_irq();}
        outb(0x20,0x20); if(n>=40)outb(0xA0,0x20);
    } else if(n==14){ u32 a; __asm__ volatile("mov %%cr2,%0":"=r"(a)); paging_fault(a); }
    else if(n==0){ panic("divide by zero"); }
}
