#ifndef _DRIVERS2_H
#define _DRIVERS2_H
#include <types.h>
void acpi_init(void); int acpi_present(void); u32 acpi_rsdt(void); u32 acpi_find(const char*sig);
void lapic_init(void); void lapic_eoi(void); int lapic_present(void); u32 lapic_id(void);
void ioapic_init(void); void ioapic_write(u8 reg,u32 v); u32 ioapic_read(u8 reg); int ioapic_present(void);
void dma_mask(u8 ch,int mask); void dma_reset(void); void dma_set_addr(u8 ch,u32 addr); u8 dma_read(u8 ch); void dma_write(u8 ch,u8 v);
void parallel_init(void); void parallel_write(u8 b); u8 parallel_read(void); int parallel_present(void);
void serial2_init(void); void serial2_putc(char c); char serial2_getc(void); int serial2_present(void);
void ahci_init(void); int ahci_present(void); u32 ahci_abar(void);
u64 tsc_read(void); void tsc_wait(u64 cycles);
u64 msr_read(u32 reg); void msr_write(u32 reg,u64 val);
void diag_put(u8 v); u8 diag_get(void);
void smp_init(void); u32 smp_cpus(void);
void vbe_init(void); int vbe_present(void); u32 vbe_width(void); u32 vbe_height(void);
#endif
