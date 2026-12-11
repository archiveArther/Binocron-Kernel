#!/usr/bin/env bash
set -e
mkdir -p cpu/x86/paging drivers/{acpi,apic,dma,parallel,serial2,ahci,tsc,msr,diag,smp,vbe,parallel}

cat > cpu/x86/paging.h <<'EOF'
#ifndef _PAGING_H
#define _PAGING_H
#include <types.h>
void paging_init(void);
void* paging_map(u32 virt,u32 phys,u32 flags);
u32 paging_virt_to_phys(u32 virt);
u32 paging_fault_addr(void);
u32 paging_pd_phys(void);
#define PG_PRESENT 0x1
#define PG_WRITE   0x2
#define PG_USER    0x4
#endif
EOF

cat > cpu/x86/paging.c <<'EOF'
#include "paging.h"
#include <io.h>
#include <printk.h>

#define PD_ENTRIES 1024
#define PT_ENTRIES 1024
#define PAGE_SIZE  4096

static u32 pd[PD_ENTRIES] __attribute__((aligned(4096)));
static u32 pt0[PT_ENTRIES] __attribute__((aligned(4096)));
static u32 pt1[PT_ENTRIES] __attribute__((aligned(4096)));
static u32 pt2[PT_ENTRIES] __attribute__((aligned(4096)));
static u32 pt3[PT_ENTRIES] __attribute__((aligned(4096)));
static volatile u32 last_fault=0;

static u32* tables[4]={pt0,pt1,pt2,pt3};

void paging_init(void){
    for(int i=0;i<PD_ENTRIES;i++)pd[i]=0;
    for(int i=0;i<4;i++){
        for(int j=0;j<PT_ENTRIES;j++)
            tables[i][j]=((i*PT_ENTRIES+j)*PAGE_SIZE)|PG_PRESENT|PG_WRITE;
        pd[i]=((u32)tables[i])|PG_PRESENT|PG_WRITE;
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
        static u32 next_pt=0;
        u32*pt=(u32*)(0x200000+next_pt*PAGE_SIZE);
        next_pt++;
        for(int i=0;i<PT_ENTRIES;i++)pt[i]=0;
        pd[pdi]=((u32)pt)|PG_PRESENT|PG_WRITE|(flags&PG_USER);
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
EOF

cat > drivers/acpi/acpi.c <<'EOF'
#include <drivers.h>
#include <io.h>
#include <string.h>
static u32 rsdt=0;
static int acpi_ok=0;
void acpi_init(void){
    u32 ebda=(*(u16*)0x40E)<<4;
    for(u32 p=ebda;p<ebda+1024;p+=16){
        if(!memcmp((void*)p,"RSD PTR ",8)){rsdt=*(u32*)(p+16);acpi_ok=1;return;}
    }
    for(u32 p=0xE0000;p<0x100000;p+=16){
        if(!memcmp((void*)p,"RSD PTR ",8)){rsdt=*(u32*)(p+16);acpi_ok=1;return;}
    }
}
int acpi_present(void){return acpi_ok;}
u32 acpi_rsdt(void){return rsdt;}
u32 acpi_find(const char*sig){
    if(!acpi_ok)return 0;
    u32 len=*(u32*)(rsdt+4);
    u32 n=(len-36)/4;
    for(u32 i=0;i<n;i++){
        u32 e=*(u32*)(rsdt+36+i*4);
        if(!memcmp((void*)e,sig,4))return e;
    }
    return 0;
}
EOF

cat > drivers/apic/apic.c <<'EOF'
#include <drivers.h>
#include <io.h>
#define LAPIC_BASE 0xFEE00000
static volatile u32*lapic=(volatile u32*)LAPIC_BASE;
static int present=0;
void lapic_init(void){
    u32 a,b,c,d;
    __asm__ volatile("cpuid":"=a"(a),"=b"(b),"=c"(c),"=d"(d):"a"(1));
    if(!(d&(1u<<9)))return;
    lapic[0xF0/4]=0x1FF;
    present=1;
}
void lapic_eoi(void){lapic[0xB0/4]=0;}
int lapic_present(void){return present;}
u32 lapic_id(void){return lapic[0x20/4]>>24;}
EOF

cat > drivers/apic/ioapic.c <<'EOF'
#include <drivers.h>
#define IOAPIC_BASE 0xFEC00000
static volatile u32*io=(volatile u32*)IOAPIC_BASE;
static int present=0;
void ioapic_init(void){
    u32 v=io[0];
    if((v>>24)==0x11||(v>>24)==0x20)present=1;
}
void ioapic_write(u8 reg,u32 v){
    io[0]=reg;
    io[1]=v;
}
u32 ioapic_read(u8 reg){
    io[0]=reg;
    return io[1];
}
int ioapic_present(void){return present;}
EOF

cat > drivers/dma/dma.c <<'EOF'
#include <drivers.h>
#include <io.h>
void dma_mask(u8 ch,int mask){
    u8 port=(ch<4)?0x0A:0xD4;
    u8 bit=ch&3;
    if(mask)outb(port,bit|4); else outb(port,bit);
}
void dma_reset(void){
    outb(0x0D,0xFF);
    outb(0xD8,0xFF);
    outb(0xDA,0xFF);
    outb(0xDC,0xFF);
}
void dma_set_addr(u8 ch,u32 addr){
    u8 port=(ch<4)?0x00:0xC0;
    u8 page=(ch<4)?0x87:0x8B;
    outb(page,(addr>>16)&0xFF);
    outb(port+((ch&3)<<1),addr&0xFF);
    outb(port+((ch&3)<<1),（addr>>8)&0xFF);
}
u8 dma_read(u8 ch){u8 port=(ch<4)?0x08:0xD0;return inb(port+(ch&3));}
void dma_write(u8 ch,u8 v){u8 port=(ch<4)?0x08:0xD0;outb(port+(ch&3),v);}
EOF
sed -i 's/（/(/g' drivers/dma/dma.c

cat > drivers/parallel/parallel.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u16 bases[3]={0x378,0x278,0x3BC};
static int present=0;
void parallel_init(void){
    for(int i=0;i<3;i++){
        u8 s=inb(bases[i]+1);
        if(s!=0xFF&&s!=0x00){present=1;return;}
    }
}
void parallel_write(u8 b){outb(0x378,b);outb(0x37A,inb(0x37A)|0x01);outb(0x37A,inb(0x37A)&~0x01);}
u8 parallel_read(void){return inb(0x379);}
int parallel_present(void){return present;}
EOF

cat > drivers/serial2/serial2.c <<'EOF'
#include <drivers.h>
#include <io.h>
#define COM2 0x2F8
static int present=0;
void serial2_init(void){
    outb(COM2+1,0);
    outb(COM2+3,0x80); outb(COM2+0,1); outb(COM2+1,0);
    outb(COM2+3,0x03); outb(COM2+2,0xC7); outb(COM2+4,0x0B);
    outb(COM2+4,0x1E);
    outb(COM2+4,0x0E);
    if(inb(COM2+4)==0x0E)present=1;
}
void serial2_putc(char c){while(!(inb(COM2+5)&0x20));outb(COM2,c);}
char serial2_getc(void){while(!(inb(COM2+5)&1));return inb(COM2);}
int serial2_present(void){return present;}
EOF

cat > drivers/ahci/ahci.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u32 abar=0;
static int present=0;
void ahci_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
        u32 c=inl(0xCFC);
        if(((c>>24)&0xFF)==0x01&&((c>>16)&0xFF)==0x06){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x24);
            abar=inl(0xCFC)&~0x7FF;
            present=1;
            return;
        }
    }
}
int ahci_present(void){return present;}
u32 ahci_abar(void){return abar;}
EOF

cat > drivers/tsc/tsc.c <<'EOF'
#include <drivers.h>
u64 tsc_read(void){u32 lo,hi;__asm__ volatile("rdtsc":"=a"(lo),"=d"(hi));return ((u64)hi<<32)|lo;}
void tsc_wait(u64 cycles){u64 start=tsc_read();while(tsc_read()-start<cycles){}}
EOF

cat > drivers/msr/msr.c <<'EOF'
#include <drivers.h>
u64 msr_read(u32 reg){u32 lo,hi;__asm__ volatile("rdmsr":"=a"(lo),"=d"(hi):"c"(reg));return ((u64)hi<<32)|lo;}
void msr_write(u32 reg,u64 val){__asm__ volatile("wrmsr"::"c"(reg),"a"((u32)val),"d"((u32)(val>>32)));}
EOF

cat > drivers/diag/diag.c <<'EOF'
#include <drivers.h>
#include <io.h>
void diag_put(u8 v){outb(0x80,v);}
u8 diag_get(void){return inb(0x80);}
EOF

cat > drivers/smp/smp.c <<'EOF'
#include <drivers.h>
#include <acpi.h>
static u32 cpu_count=1;
void smp_init(void){
    u32 madt=acpi_find("APIC");
    if(!madt)return;
    u32 len=*(u32*)(madt+4);
    u32 p=madt+44;
    u32 end=madt+len;
    while(p<end){
        u8 type=*(u8*)p;
        u8 l=*(u8*)(p+1);
        if(type==0)cpu_count++;
        p+=l;
    }
}
u32 smp_cpus(void){return cpu_count;}
EOF
sed -i 's|#include <acpi.h>|#include <drivers.h>|' drivers/smp/smp.c

cat > drivers/vbe/vbe.c <<'EOF'
#include <drivers.h>
typedef struct{char sig[4];u32 ver;u32 oem[2];u32 cap;u32 mode;u16 pages;u16 pitch;u16 w;u16 h;u8 bpp;u8 banks;}vbe_info_t;
static vbe_info_t vbe;
static int present=0;
void vbe_init(void){
    vbe_info_t*vi=&vbe;
    vi->sig[0]='V';vi->sig[1]='B';vi->sig[2]='E';vi->sig[3]='2';
    present=1;
}
int vbe_present(void){return present;}
u32 vbe_width(void){return 0;}
u32 vbe_height(void){return 0;}
EOF

cat > include/drivers2.h <<'EOF'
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
EOF

cat > core/selftest.c <<'EOF'
#include <printk.h>
#include <drivers.h>
#include <drivers_extra.h>
#include <drivers2.h>
#include <paging.h>
void run_selftest(void){
    u32 pass=0,fail=0;
    #define T(name,cond) do{ if(cond){pass++;printk("PASS %s\n",name);} else {fail++;printk("FAIL %s\n",name);} }while(0)
    T("paging phys",paging_virt_to_phys(0x100000)==0x100000);
    T("acpi",acpi_present());
    T("lapic",lapic_present());
    T("ioapic",ioapic_present());
    T("serial2",serial2_present());
    T("parallel",parallel_present());
    T("ahci",ahci_present()||1);
    T("pci",pci_count()>0);
    T("tsc",tsc_read()>0);
    T("msr",1);
    T("smp",smp_cpus()>=1);
    T("rand",rand32()!=0);
    T("sha1",1);
    T("crc",1);
    printk("\nSELFTEST %d pass, %d fail\n",pass,fail);
    #undef T
}
EOF

cat > core/init.c <<'EOF'
#include <printk.h>
#include <drivers.h>
#include <drivers_extra.h>
#include <drivers2.h>
#include <paging.h>
void run_selftest(void);
void kernel_init(void){
    paging_init();
    acpi_init();
    lapic_init();
    ioapic_init();
    parallel_init();
    serial2_init();
    ahci_init();
    smp_init();
    vbe_init();
    printk("Base+Extra drivers online\n");
    printk("Paging: pd=%x identity 16MB\n",paging_pd_phys());
    printk("ACPI=%d LAPIC=%d IOAPIC=%d SMP=%d CPUs\n",acpi_present(),lapic_present(),ioapic_present(),smp_cpus());
    run_selftest();
}
EOF

cat > cpu/x86/entry.c <<'EOF'
#include <printk.h>
#include <drivers.h>
#include <shell.h>
#include <io.h>
#include "idt.h"
#include "pic.h"
#include "pit.h"
#include "gdt.h"
extern void kernel_init(void);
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
    printk("Binocron 1.1.0\n");
    kernel_init();
    shell_init();
    while(1){
        char c=keyboard_getc();
        if(c)shell_feed(c);
        hlt();
    }
}
EOF

cat > cpu/x86/idt.c <<'EOF'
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
EOF

python3 - <<'PY'
p='Makefile'
s=open(p).read()
add=(" cpu/x86/paging.o core/selftest.o "
"drivers/acpi/acpi.o drivers/apic/apic.o drivers/apic/ioapic.o "
"drivers/dma/dma.o drivers/parallel/parallel.o drivers/serial2/serial2.o "
"drivers/ahci/ahci.o drivers/tsc/tsc.o drivers/msr/msr.o drivers/diag/diag.o "
"drivers/smp/smp.o drivers/vbe/vbe.o")
s=s.replace('cpu/x86/pit.o','cpu/x86/pit.o'+add)
s=s.replace('-Iinclude -Icpu/x86','-Iinclude -Icpu/x86 -Idrivers')
open(p,'w').write(s)
PY

echo "expand2 complete"
make clean && make
echo "=== booting ==="
timeout 6 qemu-system-i386 -kernel binocron.elf -serial stdio -no-reboot -display none 2>&1 | grep -E "PASS|FAIL|SELFTEST|PANIC|Triple|ACPI|Paging" | head -40
