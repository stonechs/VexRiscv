import random
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "script/jtag_port/host"))
import murax_compact_debug as debug


def encode_response(word):
    return bytes([((word >> (7 * i)) & 0x7f) << 1 for i in range(4)] +
                 [((word >> 28) & 7) << 5, ((word >> 31) & 1) << 7])


class CompactHostTests(unittest.TestCase):
    def test_scan_all_bits(self):
        rng = random.Random(431)
        words = [0, 0xffffffff] + [1 << i for i in range(32)]
        words += [rng.getrandbits(32) for _ in range(100)]
        for word in words:
            with self.subTest(word=hex(word)):
                with patch.object(debug, "send", side_effect=[b"", encode_response(word), b""]) as send:
                    self.assertEqual(debug.scan_compact_user2(object()), word)
                    self.assertEqual(send.call_count, 3)
                    self.assertEqual(send.call_args_list[0].args[1], b"\x4b\x02\x01")
                    command = bytes((0x3b, 0x06, 0)) * 4 + bytes((0x3b, 0x02, 0, 0x6b, 0, 1))
                    self.assertEqual(send.call_args_list[1].args[1:], (command, 6))
                    self.assertEqual(send.call_args_list[2].args[1], b"\x4b\x01\x01")

    def test_mailbox_read_transaction(self):
        dev = object()
        with patch.object(debug, "select_ir") as select, \
             patch.object(debug, "send_tokens") as tokens, \
             patch.object(debug, "read_words", return_value=[0xdeadbeef]) as read:
            self.assertEqual(debug.read_mailbox(dev), 0xdeadbeef)
            select.assert_called_once_with(dev, debug.IR_USER1)
            tokens.assert_called_once_with(dev, [
                debug.control_token(debug.OP_SET_ADDR, 0x3000),
                debug.control_token(debug.OP_READ)])
            read.assert_called_once_with(dev, 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
