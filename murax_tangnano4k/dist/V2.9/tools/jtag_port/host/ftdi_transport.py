"""D2XX transport adapted from GoWinJtagLoader ff1b2e8."""
import ctypes
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
DEFAULT_DLL = Path(r"C:\Gowin\Gowin_V1.9.11.03_Education_x64\Programmer\bin\ftd2xx.dll")

class FTDI:
    """Minimal D2XX binding, deliberately limited to USB channel A and MPSSE."""

    def __init__(self, dll_path: Path, channel: int = 0) -> None:
        self.dll = ctypes.WinDLL(str(dll_path))
        self.handle = ctypes.c_void_p()
        self._declare()
        count = ctypes.c_ulong()
        self._ok(self.dll.FT_CreateDeviceInfoList(ctypes.byref(count)), "FT_CreateDeviceInfoList")
        print(f"D2XX device count: {count.value}")
        for i in range(count.value):
            flags = ctypes.c_ulong()
            device_type = ctypes.c_ulong()
            device_id = ctypes.c_ulong()
            loc_id = ctypes.c_ulong()
            serial = ctypes.create_string_buffer(16)
            description = ctypes.create_string_buffer(64)
            info_handle = ctypes.c_void_p()
            self._ok(
                self.dll.FT_GetDeviceInfoDetail(
                    i,
                    ctypes.byref(flags),
                    ctypes.byref(device_type),
                    ctypes.byref(device_id),
                    ctypes.byref(loc_id),
                    serial,
                    description,
                    ctypes.byref(info_handle),
                ),
                f"FT_GetDeviceInfoDetail({i})",
            )
            print(
                f"  [{i}] desc={description.value.decode(errors='replace')!r} "
                f"serial={serial.value.decode(errors='replace')!r} "
                f"type=0x{device_type.value:X} loc={loc_id.value}"
            )
        self._ok(self.dll.FT_Open(channel, ctypes.byref(self.handle)), f"FT_Open({channel})")
        print(f"Opened D2XX index {channel}, handle=0x{self.handle.value:X}")

    def _declare(self) -> None:
        d = self.dll
        d.FT_CreateDeviceInfoList.argtypes = [ctypes.POINTER(ctypes.c_ulong)]
        d.FT_CreateDeviceInfoList.restype = ctypes.c_ulong
        d.FT_GetDeviceInfoDetail.argtypes = [
            ctypes.c_ulong,
            ctypes.POINTER(ctypes.c_ulong),
            ctypes.POINTER(ctypes.c_ulong),
            ctypes.POINTER(ctypes.c_ulong),
            ctypes.POINTER(ctypes.c_ulong),
            ctypes.POINTER(ctypes.c_char),
            ctypes.POINTER(ctypes.c_char),
            ctypes.POINTER(ctypes.c_void_p),
        ]
        d.FT_GetDeviceInfoDetail.restype = ctypes.c_ulong
        d.FT_Open.argtypes = [ctypes.c_int, ctypes.POINTER(ctypes.c_void_p)]
        d.FT_Open.restype = ctypes.c_ulong
        d.FT_Close.argtypes = [ctypes.c_void_p]
        d.FT_Close.restype = ctypes.c_ulong
        d.FT_ResetDevice.argtypes = [ctypes.c_void_p]
        d.FT_ResetDevice.restype = ctypes.c_ulong
        d.FT_Purge.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
        d.FT_Purge.restype = ctypes.c_ulong
        d.FT_SetBitMode.argtypes = [ctypes.c_void_p, ctypes.c_ubyte, ctypes.c_ubyte]
        d.FT_SetBitMode.restype = ctypes.c_ulong
        d.FT_SetLatencyTimer.argtypes = [ctypes.c_void_p, ctypes.c_ubyte]
        d.FT_SetLatencyTimer.restype = ctypes.c_ulong
        d.FT_SetTimeouts.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong]
        d.FT_SetTimeouts.restype = ctypes.c_ulong
        d.FT_Write.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong)]
        d.FT_Write.restype = ctypes.c_ulong
        d.FT_Read.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong)]
        d.FT_Read.restype = ctypes.c_ulong
        d.FT_GetQueueStatus.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_ulong)]
        d.FT_GetQueueStatus.restype = ctypes.c_ulong

    @staticmethod
    def _ok(status: int, operation: str) -> None:
        if status != 0:
            raise RuntimeError(f"{operation} failed with FT_STATUS={status}")

    def call(self, name: str, *args: object) -> int:
        status = getattr(self.dll, name)(self.handle, *args)
        self._ok(status, name)
        return status

    def write(self, data: bytes) -> int:
        buf = ctypes.create_string_buffer(data)
        written = ctypes.c_ulong()
        self.call("FT_Write", buf, len(data), ctypes.byref(written))
        if written.value != len(data):
            raise RuntimeError(f"FT_Write short write: {written.value}/{len(data)}")
        return written.value

    def queue_size(self) -> int:
        count = ctypes.c_ulong()
        self.call("FT_GetQueueStatus", ctypes.byref(count))
        return count.value

    def read_exact_queued(self, size: int) -> bytes:
        buf = ctypes.create_string_buffer(size)
        got = ctypes.c_ulong()
        self.call("FT_Read", buf, size, ctypes.byref(got))
        return buf.raw[: got.value]

    def close(self) -> None:
        if self.handle:
            self._ok(self.dll.FT_Close(self.handle), "FT_Close")
            self.handle = ctypes.c_void_p()

class Tee:
    """Mirror console output into a build/ log for later comparison."""

    def __init__(self, *streams: object) -> None:
        self.streams = streams

    def write(self, value: str) -> int:
        for stream in self.streams:
            stream.write(value)
            stream.flush()
        return len(value)

    def flush(self) -> None:
        for stream in self.streams:
            stream.flush()
