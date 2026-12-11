#include <drivers.h>
#include <io.h>
static int count=0;
void pci_scan(void){for(int b=0;b<8;b++)for(int d=0;d<32;d++){outl(0xCF8,0x80000000|(b<<16)|(d<<11));if((inl(0xCFC)&0xFFFF)!=0xFFFF)count++;}}
int pci_count(void){return count;}
