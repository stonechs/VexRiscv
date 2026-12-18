"""Read USER2 loader status and the previous scan's PC snapshot."""
import argparse
import time

from tangnano4k_d2xx_user1_scan import configure, send, tap_reset
from ftdi_transport import DEFAULT_DLL, FTDI
from murax_jtag_load import IR_USER2, select_ir


def scan_user2(dev):
    send(dev, b"\x4b\x02\x01")
    # 79 data bits, followed by the final bit with TMS high.
    command = bytes((0x3b, 0x06, 0)) * 11 + bytes((0x3b, 0x01, 0, 0x6b, 0x00, 1))
    raw = send(dev, command, 13)
    send(dev, b"\x4b\x01\x01")
    value = sum(((raw[i] >> 1) & 0x7f) << (7 * i) for i in range(11))
    value |= ((raw[11] >> 6) & 0x3) << 77
    value |= ((raw[12] >> 7) & 1) << 79
    return value


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--ftd2xx', default=DEFAULT_DLL, type=type(DEFAULT_DLL))
    parser.add_argument('--channel', type=int, choices=(0, 1), default=0)
    parser.add_argument('--count', type=int, default=1)
    parser.add_argument('--interval', type=float, default=0.1)
    args = parser.parse_args()
    if args.count < 1 or args.interval < 0:
        parser.error('count must be positive and interval non-negative')
    dev = FTDI(args.ftd2xx, args.channel)
    try:
        configure(dev)
        tap_reset(dev)
        select_ir(dev, IR_USER2)
        scan_user2(dev)  # Request a fresh system-clock snapshot.
        for _ in range(args.count):
            send(dev, b'\x4b\x07\x00' * 4)  # 32 idle clocks for CDC settling.
            value = scan_user2(dev)
            print(f'STATUS=0x{value & 255:02X} PC=0x{(value >> 8) & 0xffffffff:08X} '
                  f'DATA=0x{(value >> 40) & 0xffffffff:08X} SEQ={(value >> 72) & 255}', flush=True)
            time.sleep(args.interval)
    finally:
        dev.close()


if __name__ == '__main__':
    main()
