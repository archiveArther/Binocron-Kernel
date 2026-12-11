#ifndef _IDT_H
#define _IDT_H
#include <types.h>
void idt_init(void); void idt_set_gate(int n,u32 base,u16 sel,u8 flags); void isr_dispatch(int n);
#endif
