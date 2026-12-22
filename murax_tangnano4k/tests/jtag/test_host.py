import pathlib
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / 'script/jtag_port/host'))
import murax_jtag_debug as debug
import murax_jtag_load as loader


class HostTests(unittest.TestCase):
    def test_user2_bit_packing(self):
        value = 0x7a123456788000001000
        raw = [((value >> (7 * i)) & 0x7f) << 1 for i in range(11)]
        raw += [((value >> 77) & 3) << 6, ((value >> 79) & 1) << 7]
        with patch.object(debug, 'send', side_effect=[b'', bytes(raw), b'']):
            self.assertEqual(debug.scan_user2(None), value)

    def test_tokens(self):
        self.assertEqual(loader.control_token(loader.OP_HOLD_CPU), 0x104000000)
        self.assertEqual(loader.data_token(0x12345678), 0x12345678)
        self.assertEqual(loader.RAM_BYTES, 8192)
        with self.assertRaises(ValueError):
            loader.data_token(1 << 32)


if __name__ == '__main__':
    unittest.main()
