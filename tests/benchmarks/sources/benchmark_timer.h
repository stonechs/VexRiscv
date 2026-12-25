#ifndef MURAX_BENCHMARK_TIMER_H
#define MURAX_BENCHMARK_TIMER_H

/* V4.6 timer-count builds reserve Timer A for benchmark timing. */
#if defined(BENCH_SINGLE_TIMER)
#define BENCHMARK_CYCLE_ADDR 0xE0000018u
static inline void benchmark_timer_init(void) {
    *(volatile unsigned int *)0xE0000000u = 0; /* clear and start */
}
#elif defined(BENCH_SIMPLE_TIMER)
#define BENCHMARK_CYCLE_ADDR 0xE0000018u
static inline void benchmark_timer_init(void) {
    volatile unsigned int * const timer = (volatile unsigned int *)0xE0000000u;
    timer[1] = 0; /* reset and stop */
    timer[0] = 0; /* start */
}
#elif defined(BENCH_TIMER_COUNT)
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
#ifdef BENCH_RAM_RESULT
#define BENCHMARK_RESULT ((volatile unsigned int *)0x00002000u)
static inline void benchmark_result_begin(void) {
    BENCHMARK_RESULT[0] = 0;
}
static inline void benchmark_result_write(unsigned int status, unsigned int cycles,
                                          unsigned int detail) {
    BENCHMARK_RESULT[1] = cycles;
    BENCHMARK_RESULT[2] = detail;
    __asm__ volatile ("" ::: "memory");
    BENCHMARK_RESULT[0] = status;
}
#endif
#endif
