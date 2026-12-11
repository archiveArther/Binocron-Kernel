#include <drivers.h>
#include <drivers2.h>
#include <drivers.h>
#include <drivers2.h>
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
