/* Single-context, static-memory, fixed-iteration performance port. */
int main(void)
{
    core_results r;
    ee_u16 seedcrc = 0;
    ee_s16 errors = 0;
    CORE_TICKS ticks;
    extern void coremark_report(int, int, ee_u32);

    r.seed1 = get_seed(1);
    r.seed2 = get_seed(2);
    r.seed3 = get_seed(3);
    r.iterations = get_seed_32(4);
    r.execs = ALL_ALGORITHMS_MASK;
    r.err = 0;
    r.memblock[0] = static_memblk;
    r.datasize = TOTAL_DATA_SIZE / NUM_ALGORITHMS;
    for (unsigned i = 0; i < NUM_ALGORITHMS; ++i)
        r.memblock[i + 1] = static_memblk + i * r.datasize;
    r.list = core_list_init(r.datasize, r.memblock[1], r.seed1);
    core_init_matrix(r.datasize, r.memblock[2],
                     (ee_s32)r.seed1 | ((ee_s32)r.seed2 << 16), &r.mat);
    core_init_state(r.datasize, r.seed1, r.memblock[3]);

    start_time();
    iterate(&r);
    stop_time();
    ticks = get_time();

    seedcrc = crc16(r.seed1, seedcrc);
    seedcrc = crc16(r.seed2, seedcrc);
    seedcrc = crc16(r.seed3, seedcrc);
    seedcrc = crc16(r.datasize, seedcrc);
    errors += check_data_types();
    errors += r.crclist != list_known_crc[3];
    errors += r.crcmatrix != matrix_known_crc[3];
    errors += r.crcstate != state_known_crc[3];
    coremark_report(errors, seedcrc == 0xe9f5 ? 3 : -1, ticks);
    return MAIN_RETURN_VAL;
}
