"""Generate directed bus-address and subword tests for the retirement harness."""
import random
from pathlib import Path
import sys


def generate():
    rng = random.Random(4847)
    code = ['.section .text.start,"ax",@progbits', '.global _start', '_start:',
            'li s0,0x2100']

    def check(reg, value):
        code.extend([f'li t6,{value & 0xffffffff:#x}', f'bne {reg},t6,fail'])

    for n in range(6):
        word = [0xa57f3281, 0x807fff00, 0xffffffff, 0x01234567][n] if n < 4 else rng.getrandbits(32)
        base = 4 * (n % 8)
        # Alternate positive and negative immediates for each byte lane.
        offset = base if n % 2 == 0 else base - 32
        code.extend([f'addi s1,s0,{32 if n % 2 else 0}', f'li t0,{word:#x}',
                     f'sw t0,{offset}(s1)'])
        for op, size, signed in [('lb', 1, True), ('lbu', 1, False),
                                 ('lh', 2, True), ('lhu', 2, False), ('lw', 4, True)]:
            for lane in range(0, 4, size):
                raw = word.to_bytes(4, 'little')[lane:lane+size]
                expected = int.from_bytes(raw, 'little', signed=signed)
                code.extend([f'{op} a0,{offset+lane}(s1)', 'addi a1,a0,1'])
                check('a1', expected + 1)
        for op, size in [('sb', 1), ('sh', 2), ('sw', 4)]:
            for lane in range(0, 4, size):
                value = rng.getrandbits(32)
                mask = ((1 << (8 * size)) - 1) << (8 * lane)
                expected = (word & ~mask) | ((value << (8 * lane)) & mask)
                code.extend([f'li t0,{word:#x}', f'sw t0,{offset}(s1)',
                             f'li t0,{value:#x}', f'{op} t0,{offset+lane}(s1)',
                             f'lw a0,{offset}(s1)'])
                check('a0', expected)
        code.extend([f'lw zero,{offset}(s1)', f'addi t1,s1,{offset}',
                     'lw a0,0(t1)', 'sw a0,4(t1)', 'lw a1,4(t1)'])
        check('a1', expected)
    code.extend(['li t1,0x80000001', 'j finish', 'fail: li t1,0x40000001',
                 'finish: li t0,0x2000', 'sw t1,0(t0)', 'j finish'])
    return '\n'.join(code) + '\n'


if __name__ == '__main__':
    Path(sys.argv[1]).write_text(generate(), encoding='ascii')
