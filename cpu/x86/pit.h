#ifndef _PIT_H
#define _PIT_H
#include <types.h>
void pit_init(u32 hz); u64 timer_ticks(void); void sleep_ms(u32 ms);
#endif
