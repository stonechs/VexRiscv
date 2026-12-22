#include "coremark.h"
#include "core_portme.h"
#include "../benchmark_timer.h"

#if PERFORMANCE_RUN
volatile ee_s32 seed1_volatile = 0, seed2_volatile = 0, seed3_volatile = 0x66;
#elif VALIDATION_RUN
volatile ee_s32 seed1_volatile = 0x3415, seed2_volatile = 0x3415, seed3_volatile = 0x66;
#else
#error Select PERFORMANCE_RUN or VALIDATION_RUN
#endif
volatile ee_s32 seed4_volatile = ITERATIONS, seed5_volatile = 0;
ee_u32 default_num_contexts = 1;
static ee_u32 start_cycles, elapsed_cycles;

void start_time(void) {
#ifdef BENCH_RAM_RESULT
    benchmark_result_begin();
#endif
    benchmark_timer_init();
    start_cycles = benchmark_timer_read();
}
void stop_time(void) {
    elapsed_cycles = benchmark_timer_read() - start_cycles;
}
CORE_TICKS get_time(void) { return elapsed_cycles; }
secs_ret time_in_secs(CORE_TICKS ticks) { return ticks / CPU_HZ; }
void portable_init(core_portable *p, int *argc, char *argv[]) {
    (void)argc; (void)argv; p->portable_id = 1;
}
void portable_fini(core_portable *p) { p->portable_id = 0; }

/* No formatted output. With LTO, calls and unused format strings can be removed. */
int ee_printf(const char *fmt, ...) { (void)fmt; return 0; }

/* CRC status only. Short runs do not meet the official 10-second rule. */
void coremark_report(int errors, int known_id, ee_u32 cycles) {
    ee_u32 status = (errors == 0 && known_id >= 0) ? 0x80000000u : 0xC0000000u;
#ifdef BENCH_RAM_RESULT
    benchmark_result_write(status, cycles, (unsigned int)errors);
#else
    *(volatile ee_u32 *)0xD0000000u = status | (cycles & 0x3FFFFFFFu);
#endif
}
