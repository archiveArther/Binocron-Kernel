#!/usr/bin/env bash
set -e

cat > drivers/timer/rtc_alarm.c 2>/dev/null <<'EOF' || { mkdir -p drivers/timer; cat > drivers/timer/rtc_alarm.c <<'EOF2'
EOF
EOF2
}
mkdir -p drivers/{timer,sound,net,input,misc}

cat > drivers/timer/rtc_alarm.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u8 cmos(u8 r){outb(0x70,r);return inb(0x71);}
void rtc_alarm_set(u8 h,u8 m,u8 s){
    outb(0x70,0x01); outb(0x71,s);
    outb(0x70,0x03); outb(0x71,m);
    outb(0x70,0x05); outb(0x71,h);
    outb(0x70,0x0B); outb(0x71,cmos(0x0B)|0x20);
}
void rtc_alarm_clear(void){outb(0x70,0x0B);outb(0x71,cmos(0x0B)&~0x20);}
EOF

cat > drivers/timer/hpet.c <<'EOF'
#include <drivers.h>
#include <io.h>
#define HPET_BASE 0xFED00000
static volatile u32*hpet=(volatile u32*)HPET_BASE;
u64 hpet_read(void){
    u32 hi1,lo,hi2;
    do{hi1=hpet[0x1F4/4];lo=hpet[0x1F0/4];hi2=hpet[0x1F4/4];}while(hi1!=hi2);
    return ((u64)hi1<<32)|lo;
}
void hpet_delay_us(u32 us){
    u64 start=hpet_read();
    u64 cap=hpet[0/4];
    u32 period=cap>>32;
    u64 ticks=(u64)us*1000000000ULL/(period?period:1)/1000000ULL;
    while(hpet_read()-start<ticks){}
}
EOF

cat > drivers/sound/ac97.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u32 nabmbar=0,nambar=0;
static int ac97_present=0;
void ac97_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
        u32 c=inl(0xCFC);
        if(((c>>24)&0xFF)==0x04&&((c>>16)&0xFF)==0x01){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
            nabmbar=inl(0xCFC)&~0x3F;
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x14);
            nambar=inl(0xCFC)&~0x3F;
            ac97_present=1;
            return;
        }
    }
}
int ac97_ok(void){return ac97_present;}
EOF

cat > drivers/sound/pcspk.c <<'EOF'
#include <drivers.h>
#include <io.h>
#include <pit.h>
static u32 cur_hz=0;
void pcspk_tone(u32 hz){
    if(!hz){outb(0x61,inb(0x61)&~3);cur_hz=0;return;}
    u32 d=1193182/hz;
    outb(0x43,0xB6); outb(0x42,d&0xFF); outb(0x42,(d>>8)&0xFF);
    outb(0x61,inb(0x61)|3);
    cur_hz=hz;
}
void pcspk_off(void){pcspk_tone(0);}
u32 pcspk_freq(void){return cur_hz;}
EOF

cat > drivers/input/serial_mouse.c <<'EOF'
#include <drivers.h>
#include <io.h>
#define COM2 0x2F8
static int smx=40,smy=12; static int state=0; static u8 buf[3];
void serial_mouse_init(void){
    outb(COM2+1,0); outb(COM2+3,0x80); outb(COM2+0,12); outb(COM2+1,0);
    outb(COM2+3,0x03); outb(COM2+2,0xC7); outb(COM2+4,0x0B);
    outb(COM2+4,0x08);
    outb(COM2+0,0x4D); outb(COM2+0,0x3D); outb(COM2+0,0x53);
    outb(COM2+0,0x45); outb(COM2+0,0x31);
}
void serial_mouse_poll(void){
    while(inb(COM2+5)&1){
        u8 b=inb(COM2+0);
        if(state==0&&!(b&0x40))continue;
        buf[state++]=b;
        if(state==3){
            state=0;
            if(!(buf[0]&0x20))continue;
            smx+=(i8)((buf[0]&0x03)<<6)|(buf[1]&0x3F);
            smy+=(i8)(((buf[0]&0x0C)<<4)|(buf[2]&0x3F));
            if(smx<0)smx=0; if(smx>=80)smx=79;
            if(smy<0)smy=0; if(smy>=25)smy=24;
        }
    }
}
int serial_mouse_x(void){return smx;}
int serial_mouse_y(void){return smy;}
EOF

cat > drivers/input/joystick.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u32 axis[2]={0,0};
static u8 btns=0;
void joystick_poll(void){
    outb(0x201,0xFF);
    for(volatile int i=0;i<10;i++){}
    u32 ax=0,ay=0;
    while(inb(0x201)&1){ax++;}
    while(inb(0x201)&2){ay++;}
    axis[0]=ax; axis[1]=ay; btns=inb(0x201)>>4;
}
u32 joystick_x(void){return axis[0];}
u32 joystick_y(void){return axis[1];}
u8 joystick_buttons(void){return btns;}
EOF

cat > drivers/net/e1000.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u32 mmio=0;
static int present=0;
void e1000_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0xFFFF)continue;
        if((v&0xFFFF)==0x8086){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x08);
            u32 c=inl(0xCFC);
            if(((c>>24)&0xFF)==0x02){
                outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
                mmio=inl(0xCFC)&~0xF;
                present=1;
                return;
            }
        }
    }
}
int e1000_ok(void){return present;}
u32 e1000_mmio(void){return mmio;}
EOF

cat > drivers/net/loopback.c <<'EOF'
#include <drivers.h>
#include <string.h>
static u8 buf[1514];
static u32 len=0;
void lo_send(const void*d,u32 n){
    if(n>1514)n=1514;
    memcpy(buf,d,n); len=n;
}
u32 lo_recv(void*out){
    memcpy(out,buf,len); return len;
}
u32 lo_len(void){return len;}
EOF

cat > drivers/net/ne2000.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u16 base=0;
static int present=0;
void ne2000_init(void){
    u16 probes[]={0x300,0x280,0x320,0x340,0x360};
    for(int i=0;i<5;i++){
        outb(probes[i]+0x1F,0x21);
        outb(probes[i]+0x0E,0x49);
        if(inb(probes[i]+0x0E)==0x49){base=probes[i];present=1;return;}
    }
}
int ne2000_ok(void){return present;}
u16 ne2000_base(void){return base;}
EOF

cat > drivers/net/rtl8139.c <<'EOF'
#include <drivers.h>
#include <io.h>
static u32 mmio=0;
static int present=0;
void rtl8139_init(void){
    for(int b=0;b<8;b++)for(int d=0;d<32;d++){
        outl(0xCF8,0x80000000|(b<<16)|(d<<11));
        u32 v=inl(0xCFC);
        if((v&0xFFFF)==0x10EC&&((v>>16)&0xFFFF)==0x8139){
            outl(0xCF8,0x80000000|(b<<16)|(d<<11)|0x10);
            mmio=inl(0xCFC)&~0xF;
            present=1;
            return;
        }
    }
}
int rtl8139_ok(void){return present;}
u32 rtl8139_mmio(void){return mmio;}
EOF

cat > drivers/block/ramdisk.c <<'EOF'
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
EOF

cat > drivers/block/floppy.c <<'EOF'
#include <drivers.h>
#include <io.h>
static int motor_on=0;
void floppy_motor(int on){
    if(on){outb(0x3F2,0x1C);motor_on=1;}
    else{outb(0x3F2,0x0C);motor_on=0;}
}
int floppy_read(u8 cyl,u8 head,u8 sec,u8*out){
    floppy_motor(1);
    outb(0x3F5,0x0F); outb(0x3F5,0x08);
    outb(0x3F5,cyl); outb(0x3F5,head); outb(0x3F5,sec);
    outb(0x3F5,2); outb(0x3F5,0x12); outb(0x3F5,0x1B); outb(0x3F5,0xFF);
    for(int i=0;i<100000;i++){u8 st=inb(0x3F5);if((st&0xC0)==0xC0)break;if(st&0x80)return 0;}
    for(int i=0;i<512;i++)out[i]=inb(0x3F5);
    return 1;
}
int floppy_motor_state(void){return motor_on;}
EOF

cat > drivers/char/tty.c <<'EOF'
#include <drivers.h>
#define TTY_BUF 256
static char buf[TTY_BUF];
static u32 head=0,tail=0;
void tty_put(char c){
    u32 n=(head+1)%TTY_BUF;
    if(n==tail)return;
    buf[head]=c; head=n;
}
int tty_get(void){
    if(tail==head)return -1;
    char c=buf[tail]; tail=(tail+1)%TTY_BUF;
    return c;
}
u32 tty_count(void){return (head+TTY_BUF-tail)%TTY_BUF;}
EOF

cat > drivers/misc/cmos.c <<'EOF'
#include <drivers.h>
#include <io.h>
u8 cmos_raw(u8 reg){outb(0x70,reg);return inb(0x71);}
void cmos_write(u8 reg,u8 v){outb(0x70,reg);outb(0x71,v);}
u8 cmos_bcd(u8 v){return (v&0x0F)+((v>>4)*10);}
EOF

cat > drivers/misc/pit_oneshot.c <<'EOF'
#include <drivers.h>
#include <io.h>
void pit_oneshot_us(u32 us){
    u32 d=(1193182u*us)/1000000u;
    if(d>0xFFFF)d=0xFFFF;
    outb(0x43,0x30);
    outb(0x40,d&0xFF);
    outb(0x40,(d>>8)&0xFF);
}
u16 pit_latch_read(void){
    outb(0x43,0x00);
    u8 lo=inb(0x40);
    u8 hi=inb(0x40);
    return ((u16)hi<<8)|lo;
}
EOF

cat > drivers/misc/nmi.c <<'EOF'
#include <drivers.h>
#include <io.h>
void nmi_enable(void){outb(0x70,inb(0x71)&0x7F);}
void nmi_disable(void){outb(0x70,inb(0x71)|0x80);}
EOF

cat > drivers/misc/crc.c <<'EOF'
#include <drivers.h>
u32 crc32(const u8*p,u32 n){
    u32 c=0xFFFFFFFF;
    for(u32 i=0;i<n;i++){
        c^=p[i];
        for(int k=0;k<8;k++)c=(c>>1)^(0xEDB88320u&(0u-(c&1)));
    }
    return ~c;
}
u32 adler32(const u8*p,u32 n){
    u32 a=1,b=0;
    for(u32 i=0;i<n;i++){a=(a+p[i])%65521;b=(b+a)%65521;}
    return (b<<16)|a;
}
EOF

cat > drivers/misc/sha1.c <<'EOF'
#include <drivers.h>
static u32 rol(u32 x,int n){return (x<<n)|(x>>(32-n));}
static void block(const u8*d,u32*st){
    u32 w[80];
    for(int i=0;i<16;i++)w[i]=((u32)d[i*4]<<24)|((u32)d[i*4+1]<<16)|((u32)d[i*4+2]<<8)|d[i*4+3];
    for(int i=16;i<80;i++)w[i]=rol(w[i-3]^w[i-8]^w[i-14]^w[i-16],1);
    u32 a=st[0],b=st[1],c=st[2],dd=st[3],e=st[4];
    for(int i=0;i<80;i++){
        u32 f,k;
        if(i<20){f=(b&c)|((~b)&dd);k=0x5A827999;}
        else if(i<40){f=b^c^dd;k=0x6ED9EBA1;}
        else if(i<60){f=(b&c)|(b&dd)|(c&dd);k=0x8F1BBCDC;}
        else{f=b^c^dd;k=0xCA62C1D6;}
        u32 t=rol(a,5)+f+e+k+w[i];
        e=dd; dd=c; c=rol(b,30); b=a; a=t;
    }
    st[0]+=a; st[1]+=b; st[2]+=c; st[3]+=dd; st[4]+=e;
}
void sha1(const u8*d,u32 n,u8*out){
    u32 st[5]={0x67452301,0xEFCDAB89,0x98BADCFE,0x10325476,0xC3D2E1F0};
    u32 i=0;
    for(;i+64<=n;i+=64)block(d+i,st);
    u8 tmp[128]={0};
    u32 rem=n-i;
    for(u32 j=0;j<rem;j++)tmp[j]=d[i+j];
    tmp[rem]=0x80;
    u32 total=(rem>=56)?128:64;
    u64 bits=(u64)n*8;
    for(int j=0;j<8;j++)tmp[total-1-j]=(bits>>(j*8))&0xFF;
    block(tmp,st);
    if(total==128)block(tmp+64,st);
    for(int j=0;j<5;j++){out[j*4]=st[j]>>24;out[j*4+1]=st[j]>>16;out[j*4+2]=st[j]>>8;out[j*4+3]=st[j];}
}
EOF

cat > include/drivers_extra.h <<'EOF'
#ifndef _DRIVERS_EXTRA_H
#define _DRIVERS_EXTRA_H
#include <types.h>
void rtc_alarm_set(u8 h,u8 m,u8 s); void rtc_alarm_clear(void);
u64 hpet_read(void); void hpet_delay_us(u32 us);
void ac97_init(void); int ac97_ok(void);
void pcspk_tone(u32 hz); void pcspk_off(void); u32 pcspk_freq(void);
void serial_mouse_init(void); void serial_mouse_poll(void);
int serial_mouse_x(void); int serial_mouse_y(void);
void joystick_poll(void); u32 joystick_x(void); u32 joystick_y(void); u8 joystick_buttons(void);
void e1000_init(void); int e1000_ok(void); u32 e1000_mmio(void);
void lo_send(const void*d,u32 n); u32 lo_recv(void*out); u32 lo_len(void);
void ne2000_init(void); int ne2000_ok(void); u16 ne2000_base(void);
void rtl8139_init(void); int rtl8139_ok(void); u32 rtl8139_mmio(void);
int ramdisk_read(u32 lba,void*buf); int ramdisk_write(u32 lba,const void*buf); u32 ramdisk_sectors(void);
void floppy_motor(int on); int floppy_read(u8 cyl,u8 head,u8 sec,u8*out); int floppy_motor_state(void);
void tty_put(char c); int tty_get(void); u32 tty_count(void);
u8 cmos_raw(u8 reg); void cmos_write(u8 reg,u8 v); u8 cmos_bcd(u8 v);
void pit_oneshot_us(u32 us); u16 pit_latch_read(void);
void nmi_enable(void); void nmi_disable(void);
u32 crc32(const u8*p,u32 n); u32 adler32(const u8*p,u32 n);
void sha1(const u8*d,u32 n,u8*out);
#endif
EOF

cat > core/init.c <<'EOF'
#include <printk.h>
#include <drivers.h>
#include <drivers_extra.h>
void kernel_init(void){
    printk("Base: vga serial pit keyboard mouse pic idt gdt pci ata rtc speaker rand shell\n");
    ac97_init();
    e1000_init();
    ne2000_init();
    rtl8139_init();
    serial_mouse_init();
    printk("Extra: hpet ac97 pcspk sermouse joystick e1000 loopback ne2000 rtl8139\n");
    printk("       ramdisk floppy tty cmos oneshot nmi crc sha1\n");
}
EOF

# append shell commands
python3 - <<'PY'
import re
p='core/shell.c'
s=open(p).read()
s=s.replace('#include <pit.h>','#include <pit.h>\n#include <drivers_extra.h>')
inject=r'''
    else if(!strcmp(cmd,"hpet")){printk("\nhpet=%x\n",(u32)hpet_read());}
    else if(!strcmp(cmd,"ac97")){printk("\nac97=%d\n",ac97_ok());}
    else if(!strcmp(cmd,"tone")){pcspk_tone(880);printk("\ntone 880\n");}
    else if(!strcmp(cmd,"silence")){pcspk_off();printk("\noff\n");}
    else if(!strcmp(cmd,"joystick")){joystick_poll();printk("\njoy=%d,%d btn=%d\n",joystick_x(),joystick_y(),joystick_buttons());}
    else if(!strcmp(cmd,"e1000")){printk("\ne1000=%d mmio=%x\n",e1000_ok(),e1000_mmio());}
    else if(!strcmp(cmd,"ne2000")){printk("\nne2000=%d base=%x\n",ne2000_ok(),ne2000_base());}
    else if(!strcmp(cmd,"rtl8139")){printk("\nrtl8139=%d mmio=%x\n",rtl8139_ok(),rtl8139_mmio());}
    else if(!strcmp(cmd,"loopback")){lo_send("hello",5);char b[8]={0};u32 n=lo_recv(b);printk("\nloop %d %s\n",n,b);}
    else if(!strcmp(cmd,"ramdisk")){u8 b[512]={0};b[0]=0xAB;ramdisk_write(0,b);u8 r[512]={0};ramdisk_read(0,r);printk("\nramdisk %x sectors=%d\n",r[0],ramdisk_sectors());}
    else if(!strcmp(cmd,"floppy")){u8 b[512];if(floppy_read(0,0,1,b))printk("\nfloppy %x\n",b[0]);else printk("\nno floppy\n");}
    else if(!strcmp(cmd,"tty")){tty_put('X');printk("\ntty=%d c=%c\n",tty_count(),tty_get());}
    else if(!strcmp(cmd,"cmos")){printk("\ncmos0=%x\n",cmos_raw(0));}
    else if(!strcmp(cmd,"oneshot")){pit_oneshot_us(1000);printk("\noneshot\n");}
    else if(!strcmp(cmd,"nmi")){nmi_enable();nmi_disable();printk("\nnmi ok\n");}
    else if(!strcmp(cmd,"crc")){printk("\ncrc=%x\n",crc32((const u8*)"binocron",8));}
    else if(!strcmp(cmd,"adler")){printk("\nadler=%x\n",adler32((const u8*)"binocron",8));}
    else if(!strcmp(cmd,"sha1")){u8 h[20];sha1((const u8*)"abc",3,h);printk("\nsha1 %x%x%x%x%x\n",h[0],h[1],h[2],h[3],h[4]);}
    else if(!strcmp(cmd,"alarm")){rtc_alarm_set(7,30,0);printk("\nalarm set\n");}
'''
s=s.replace('    else printk("\\n?");',inject+'    else printk("\\n?");')
open(p,'w').write(s)
PY

# update Makefile OBJS
python3 - <<'PY'
p='Makefile'
s=open(p).read()
add=" drivers/timer/rtc_alarm.o drivers/timer/hpet.o drivers/sound/ac97.o drivers/sound/pcspk.o drivers/input/serial_mouse.o drivers/input/joystick.o drivers/net/e1000.o drivers/net/loopback.o drivers/net/ne2000.o drivers/net/rtl8139.o drivers/block/ramdisk.o drivers/block/floppy.o drivers/char/tty.o drivers/misc/cmos.o drivers/misc/pit_oneshot.o drivers/misc/nmi.o drivers/misc/crc.o drivers/misc/sha1.o"
s=s.replace('drivers/misc/rand.o','drivers/misc/rand.o'+add)
open(p,'w').write(s)
PY

echo "expanded"
find drivers -type f | sort | wc -l
make clean && make
echo "done"
