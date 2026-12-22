#ifndef MURAX_BENCHMARK_TIMER_H
#define MURAX_BENCHMARK_TIMER_H

/* V4.6 timer-count builds reserve Timer A for benchmark timing. */
#ifdef BENCH_TIMER_COUNT
#define BENCHMARK_CYCLE_ADDR 0xE0000018u
static inline void benchmark_timer_init(void) {
    volatile unsigned int * const timer = (volatile unsigned int *)0xE0000000u;
    timer[3] = 0;           /* disable ticks and automatic clear */
    timer[0] = 0xffffu;     /* prescaler reload, 65536 system clocks */
    timer[4] = 0xffffu;     /* timer limit, also clears the counter */
    timer[3] = 0x10002u;    /* prescaler tick and clear on full */
}
#else
#define BENCHMARK_CYCLE_ADDR 0xD0000008u
static inline void benchmark_timer_init(void) {}
#endif

static inline unsigned int benchmark_timer_read(void) {
    return *(volatile unsigned int *)BENCHMARK_CYCLE_ADDR;
}
#endif
