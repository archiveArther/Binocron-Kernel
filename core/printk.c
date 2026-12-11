#include <printk.h>
#include <drivers.h>
#include <io.h>

void printk(const char*fmt,...) {
    (void)fmt;
}

void panic(const char*msg){
    cli();
    serial_putc('P');
    serial_putc('A');
    serial_putc('N');
    serial_putc('I');
    serial_putc('C');
    while(1)hlt();
}
