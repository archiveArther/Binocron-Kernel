#include <drivers.h>
#include <drivers2.h>
#include <io.h>
#include <string.h>
static u32 rsdt=0;
static int acpi_ok=0;
static u32 read_abs16(u32 addr){
    u16 v;
    __asm__ volatile("movw (%1),%0":"=r"(v):"r"((u32)addr):"memory");
    return v;
}
void acpi_init(void){
    u32 ebda=(u32)read_abs16(0x40E)<<4;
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
