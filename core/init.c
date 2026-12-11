#include <printk.h>
#include <drivers.h>
#include <drivers_extra.h>
#include <drivers2.h>
#include <paging.h>
#include <vfs.h>

void kernel_init(void) {
    paging_init();
    paging_map(0xFEE00000, 0xFEE00000, PG_PRESENT | PG_WRITE);
    paging_map(0xFEC00000, 0xFEC00000, PG_PRESENT | PG_WRITE);
    
    // Map the VBE framebuffer memory (0xE0000000 to 0xFFFFFFFF)
    for (u32 addr = 0xE0000000; addr < 0xFF000000; addr += 0x400000) {
        paging_map(addr, addr, PG_PRESENT | PG_WRITE);
    }
    
    acpi_init();
    lapic_init();
    ioapic_init();
    parallel_init();
    serial2_init();
    ahci_init();
    smp_init();
    vfs_init();
}

void kernel_idle(void) {
    while (1) {
        __asm__ volatile("hlt");
    }
}
