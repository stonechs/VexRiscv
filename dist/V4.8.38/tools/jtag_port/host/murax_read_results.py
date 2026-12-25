#!/usr/bin/env python3
"""Hold Murax and read completed benchmark results from data RAM over USER1."""
import argparse
from pathlib import Path

from ftdi_transport import DEFAULT_DLL, FTDI
from tangnano4k_d2xx_user1_scan import configure, tap_reset
from murax_jtag_load import (
    IR_USER1, OP_HOLD_CPU, OP_RESUME_CPU, OP_SET_ADDR, OP_READ,
    check_status, control_token, read_words, select_ir, send_tokens,
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ftd2xx", type=Path, default=DEFAULT_DLL)
    parser.add_argument("--channel", type=int, choices=(0, 1), default=0)
    parser.add_argument("--resume", action="store_true",
                        help="release hold after reading; CPU restarts from reset")
    args = parser.parse_args()
    if not args.ftd2xx.is_file():
        parser.error(f"D2XX DLL not found: {args.ftd2xx}")
    dev = FTDI(args.ftd2xx, args.channel)
    try:
        configure(dev)
        tap_reset(dev)
        select_ir(dev, IR_USER1)
        send_tokens(dev, [control_token(OP_HOLD_CPU)])
        check_status(dev, expected_hold=True, where="HOLD")
        select_ir(dev, IR_USER1)
        send_tokens(dev, [control_token(OP_SET_ADDR, 0x2000), control_token(OP_READ)])
        words = read_words(dev, 8)
        check_status(dev, expected_hold=True, where="READ")
        if len(words) != 8:
            raise RuntimeError("Incomplete RAM read")
        print("RAM:", " ".join(f"{word:08X}" for word in words))
        print(f"STATUS=0x{words[0]:08X} CYCLES={words[1]} DETAIL={words[2]}")
        if args.resume:
            select_ir(dev, IR_USER1)
            send_tokens(dev, [control_token(OP_RESUME_CPU)])
            check_status(dev, expected_hold=False, where="RESUME")
        else:
            print("CPU remains held in reset.")
        return 0 if words[0] == 0x80000000 else 1
    finally:
        dev.close()


if __name__ == "__main__":
    raise SystemExit(main())
