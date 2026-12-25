"""Read live Mailbox via USER1 and compact PC/sequence via USER2."""
import argparse
from pathlib import Path
import time

from ftdi_transport import DEFAULT_DLL, FTDI
from tangnano4k_d2xx_user1_scan import configure, send, tap_reset
from murax_jtag_load import (
    IR_USER1, IR_USER2, OP_SET_ADDR, OP_READ, control_token, select_ir,
    send_tokens, read_words, status_errors,
)


def scan_compact_user2(dev):
    send(dev, b"\x4b\x02\x01")
    # 31 data bits and the final bit with TMS high.
    command = bytes((0x3b, 0x06, 0)) * 4 + bytes((0x3b, 0x02, 0, 0x6b, 0x00, 1))
    raw = send(dev, command, 6)
    send(dev, b"\x4b\x01\x01")
    value = sum(((raw[i] >> 1) & 0x7f) << (7 * i) for i in range(4))
    return value | (((raw[4] >> 5) & 7) << 28) | (((raw[5] >> 7) & 1) << 31)


def read_mailbox(dev):
    select_ir(dev, IR_USER1)
    send_tokens(dev, [control_token(OP_SET_ADDR, 0x3000), control_token(OP_READ)])
    return read_words(dev, 1)[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ftd2xx", type=Path, default=DEFAULT_DLL)
    parser.add_argument("--channel", type=int, choices=(0, 1), default=0)
    parser.add_argument("--count", type=int, default=1)
    parser.add_argument("--interval", type=float, default=0.1)
    args = parser.parse_args()
    if args.count < 1 or args.interval < 0:
        parser.error("count must be positive and interval non-negative")
    dev = FTDI(args.ftd2xx, args.channel)
    try:
        configure(dev)
        tap_reset(dev)
        for _ in range(args.count):
            data = read_mailbox(dev)
            select_ir(dev, IR_USER2)
            scan_compact_user2(dev)
            send(dev, b"\x4b\x07\x00" * 4)
            snapshot = scan_compact_user2(dev)
            status = snapshot & 255
            errors = status_errors(status)
            if errors:
                raise RuntimeError("USER2: " + ", ".join(errors))
            print(f"DATA=0x{data:08X} PC16=0x{(snapshot >> 8) & 65535:04X} "
                  f"SEQ={(snapshot >> 24) & 255} STATUS=0x{status:02X}", flush=True)
            time.sleep(args.interval)
    finally:
        dev.close()


if __name__ == "__main__":
    main()
