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
