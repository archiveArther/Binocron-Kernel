#include <drivers.h>
#include <string.h>
#define RAMDISK_SECTORS 2048
static u8 data[RAMDISK_SECTORS*512];
int ramdisk_read(u32 lba,void*buf){
    if(lba>=RAMDISK_SECTORS)return 0;
    memcpy(buf,data+lba*512,512); return 1;
}
int ramdisk_write(u32 lba,const void*buf){
    if(lba>=RAMDISK_SECTORS)return 0;
    memcpy(data+lba*512,buf,512); return 1;
}
u32 ramdisk_sectors(void){return RAMDISK_SECTORS;}
