/* Single-context, static-memory, fixed-iteration performance port. */
int main(void)
{
    core_results r;
    ee_s16 errors = 0;
    CORE_TICKS ticks;
    extern void coremark_report(int, int, ee_u32);

    r.seed1 = get_seed(1);
    r.seed2 = get_seed(2);
    r.seed3 = get_seed(3);
    r.iterations = get_seed_32(4);
    r.execs = ALL_ALGORITHMS_MASK;
    r.datasize = TOTAL_DATA_SIZE / NUM_ALGORITHMS;
    r.memblock[3] = static_memblk + 2 * r.datasize;
    r.list = core_list_init(r.datasize, (list_head *)static_memblk, r.seed1);
#ifdef BENCH_COMPACT_MATRIX_INIT
    /* Limit LTO unrolling of this untimed setup on the 8 KiB target.
       Only the initializer sees a runtime length. The benchmark still
       uses the original block size, seeds and matrix parameters. */
    volatile ee_u32 matrix_bytes = r.datasize;
#else
    ee_u32 matrix_bytes = r.datasize;
#endif
    core_init_matrix(matrix_bytes, static_memblk + r.datasize,
                     (ee_s32)r.seed1 | ((ee_s32)r.seed2 << 16), &r.mat);
    core_init_state(r.datasize, r.seed1, r.memblock[3]);

    start_time();
    iterate(&r);
    stop_time();
    ticks = get_time();

    errors += check_data_types();
    errors += r.crclist != list_known_crc[3];
    errors += r.crcmatrix != matrix_known_crc[3];
    errors += r.crcstate != state_known_crc[3];
    coremark_report(errors, r.seed1 == 0 && r.seed2 == 0 && r.seed3 == 0x66 ? 3 : -1, ticks);
    return MAIN_RETURN_VAL;
}
