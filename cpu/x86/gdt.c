#include "gdt.h"
#include <types.h>
struct gdt_entry {
    u16 limit_low;
    u16 base_low;
    u8  base_middle;
    u8  access;
    u8  granularity;
    u8  base_high;
} __attribute__((packed));
struct gdt_ptr {
    u16 limit;
    u32 base;
} __attribute__((packed));
static struct gdt_entry gdt[3];
static struct gdt_ptr gp;
static void set_gate(int i, u32 base, u32 limit, u8 access, u8 gran) {
    gdt[i].base_low     = base & 0xFFFF;
    gdt[i].base_middle  = (base >> 16) & 0xFF;
    gdt[i].base_high    = (base >> 24) & 0xFF;
    gdt[i].limit_low    = limit & 0xFFFF;
    gdt[i].granularity  = ((limit >> 16) & 0x0F) | (gran & 0xF0);
    gdt[i].access       = access;
}
void gdt_init(void) {
    set_gate(0, 0, 0,          0x00, 0x00);
    set_gate(1, 0, 0xFFFFF,    0x9A, 0xCF);
    set_gate(2, 0, 0xFFFFF,    0x92, 0xCF);
    gp.limit = sizeof(gdt) - 1;
    gp.base  = (u32)&gdt;
    __asm__ volatile("lgdt %0" :: "m"(gp));
    __asm__ volatile(
        "ljmp $0x08, $1f\n"
        "1:\n"
        "mov $0x10, %ax\n"
        "mov %ax, %ds\n"
        "mov %ax, %es\n"
        "mov %ax, %fs\n"
        "mov %ax, %gs\n"
        "mov %ax, %ss\n"
    );
}
