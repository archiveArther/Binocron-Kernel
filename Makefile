CC      := gcc
LD      := ld
CFLAGS  := -m32 -ffreestanding -nostdlib -fno-stack-protector -fno-pic -Wall -Wextra -O2 -Iinclude -Icpu/x86 -Idrivers
LDFLAGS := -m elf_i386 -T scripts/link.ld
GREEN := \033[1;32m
BLUE  := \033[1;34m
CYAN  := \033[1;36m
RESET := \033[0m

OBJS := fs/vfs.o cpu/x86/boot.o cpu/x86/entry.o cpu/x86/gdt.o cpu/x86/idt.o cpu/x86/pic.o cpu/x86/pit.o cpu/x86/paging.o  drivers/acpi/acpi.o drivers/apic/apic.o drivers/apic/ioapic.o drivers/dma/dma.o drivers/parallel/parallel.o drivers/serial2/serial2.o drivers/ahci/ahci.o drivers/tsc/tsc.o drivers/msr/msr.o drivers/diag/diag.o drivers/smp/smp.o drivers/vbe/vbe.o core/init.o core/printk.o core/panic.o  lib/string.o lib/mem.o lib/vsprintf.o drivers/video/vga.o drivers/char/serial.o drivers/char/keyboard.o drivers/char/mouse.o drivers/block/ata.o drivers/misc/rtc.o drivers/misc/pci.o drivers/misc/speaker.o drivers/misc/rand.o drivers/timer/rtc_alarm.o drivers/timer/hpet.o drivers/sound/ac97.o drivers/sound/pcspk.o drivers/input/serial_mouse.o drivers/input/joystick.o drivers/net/e1000.o drivers/net/loopback.o drivers/net/ne2000.o drivers/net/rtl8139.o drivers/block/ramdisk.o drivers/block/floppy.o drivers/char/tty.o drivers/misc/cmos.o drivers/misc/pit_oneshot.o drivers/misc/nmi.o drivers/misc/crc.o drivers/misc/sha1.o
TARGET := binocron.elf

all: $(TARGET)
	@printf "$(GREEN)  BUILD  $(RESET)%s\n" "$(TARGET)"

$(TARGET): $(OBJS) scripts/link.ld
	@printf "$(BLUE)  LINK   $(RESET)%s\n" "$@"
	@$(LD) $(LDFLAGS) -o $@ $(OBJS)

%.o: %.c
	@printf "$(CYAN)  COMPILE$(RESET) %s\n" "$<"
	@$(CC) $(CFLAGS) -c $< -o $@

%.o: %.S
	@printf "$(CYAN)  ASSEMBLE$(RESET) %s\n" "$<"
	@$(CC) $(CFLAGS) -c $< -o $@

clean:
	@printf "$(BLUE)  CLEAN  $(RESET)\n"
	@rm -f $(OBJS) $(TARGET)

run: $(TARGET)
	@qemu-system-i386 -kernel $(TARGET) -serial stdio

.PHONY: all clean run
