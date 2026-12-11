#include <printk.h>
#include <drivers.h>
#include <io.h>
#include "idt.h"
#include "pic.h"
#include "pit.h"
#include "gdt.h"

extern void kernel_init(void);
extern void kernel_idle(void);

void kernel_main(void){
    gdt_init();
    vga_init();
    serial_init();
    pit_init(1000);
    keyboard_init();
    mouse_init();
    pic_remap();
    idt_init();
    pci_scan();
    sti();
    
    fb_clear(0x001E1E1E);
    fb_draw_rect(100, 100, 400, 300, 0x003A6EA5);
    fb_draw_rect(100, 100, 400, 30, 0x000078D7);
    
    kernel_init();
    kernel_idle();
}
