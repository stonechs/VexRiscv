# V2.5 CoreMark

使用相邻的 `coremark-rv32i` 中的 CoreMark 源码，已验证提交 `96a71e474305e2ba177bcc5427a46f5429582bc8`。可用 `-CoreMarkRoot` 指定源码目录。平台适配使用 V2.5 的 8 KiB 指令 RAM 和 4 KiB 数据 RAM。

    ./tests/coremark/build.ps1 -Iterations 1
    ./tests/coremark/test_v25.ps1 -Iterations 1

编译器为 xPack GCC 15.2.0，RV32I/ILP32，启用 `-O2 -flto` 和链接松弛。输出在 `build/coremark/o2-lto-relax/trim-main/run-<次数>/`，包含性能和验证两种种子的 ELF、MAP、BIN。使用 `-Relax:$false` 可关闭松弛。BIN 按 split4k 地址布局，可供现有 JTAG 下载器使用。

`ee_printf` 为空实现。构建时在私有的 core_main 副本中移除格式化输出并加入 CRC 结果报告，保留上游源码不变。邮箱低 30 位为计时周期，高两位为 10 表示 CRC 通过，11 表示失败。CRC 状态不代表满足官方至少 10 秒的运行要求。短测试仅用于功能验证。

单核归一化分数为 `迭代次数 × 1000000 / 周期数`，单位为 CoreMark/MHz。正式成绩还须满足 CoreMark 的运行和报告规则。

## 一次迭代的映射大小

| 配置 | .text | .rodata | .data | .bss | 数据区合计 |
|---|---:|---:|---:|---:|---:|
| 不松弛，性能 | 7340 | 788 | 8 | 2020 | 2816 |
| 松弛，性能 | 7144 | 788 | 8 | 2020 | 2816 |
| 松弛，验证 | 7144 | 788 | 16 | 2012 | 2816 |

单位为字节。松弛版指令区剩 1048 B，数据区剩 1280 B 供栈使用。显式移除 main 的格式化输出后，数据区大小未变化，原先 LTO 已消除这些字符串。

不松弛版性能种子经 Icarus RTL 仿真一次，CRC 通过，计时 1,094,262 拍，约 0.913858 CoreMark/MHz。松弛版已编译，尚未进行 RTL 仿真。

CoreMark 仿真默认关闭波形。需要定位时可为 `test_v25.ps1` 添加 `-Waveform`，VCD 写入对应的仿真目录。

## Verilator 仿真

运行 `./tests/coremark/test_v25_verilator.ps1 -Iterations 1`。已有固件时可加 `-SkipFirmwareBuild`。脚本固定使用 C++17 编译 Verilator 生成代码，默认关闭波形。松弛版实测 CRC 通过，1,083,324 拍，与 Icarus 一致。工具链见 [环境记录](../../docs/environment.md)。
