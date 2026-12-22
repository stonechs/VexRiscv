import importlib.util
from pathlib import Path
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / "script/jtag_port/patch_prediction.py"
SPEC = importlib.util.spec_from_file_location("patch_prediction", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class PredictionPatchTest(unittest.TestCase):
    def test_patch_and_repeat(self):
        with tempfile.TemporaryDirectory() as directory:
            stage = Path(directory)
            source = stage / "src/main/scala/vexriscv/plugin/Fetcher.scala"
            source.parent.mkdir(parents=True)
            original = b"predictionJumpInterface.valid := decode.arbitration.isValid && decodePrediction.cmd.hadBranch\r\n"
            source.write_bytes(original)
            MODULE.patch_prediction(stage)
            patched = original.replace(b"isValid", b"isFiring")
            self.assertEqual(source.read_bytes(), patched)
            MODULE.patch_prediction(stage)
            self.assertEqual(source.read_bytes(), patched)

    def test_unexpected_source_is_unchanged(self):
        with tempfile.TemporaryDirectory() as directory:
            stage = Path(directory)
            source = stage / "src/main/scala/vexriscv/plugin/Fetcher.scala"
            source.parent.mkdir(parents=True)
            source.write_bytes(b"unexpected")
            with self.assertRaises(ValueError):
                MODULE.patch_prediction(stage)
            self.assertEqual(source.read_bytes(), b"unexpected")


if __name__ == "__main__":
    unittest.main()
