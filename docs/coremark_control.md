# CoreMark 一致性复测

## 结论

V4.8.29、V4.8.30、V4.8.31 在相同计算代码下均为 **260113 拍、250881 条退休指令、3.8445 CoreMark/MHz**。此前 V4.8.30 和 V4.8.31 报告的 342367 拍来自 LLVM 21.1.8 重编镜像，不能据此推断 CPU 性能下降。

|版本|原始镜像周期 / 退休|适配初始化后周期 / 退休|
|---|---:|---:|
|V4.8.29|260113 / 250881|使用原始镜像|
|V4.8.30|260113 / 250881|260113 / 250881|
|V4.8.31|260113 / 250881|260113 / 250881|

原始镜像在新版本上会发出旧定时器命令。它的零地址写入会启动新计数器，其余旧配置写入无效。适配镜像只使用各版本支持的命令，结果也一致。两类测试均通过 CRC 与结果检查。该结论适用于这三个版本的 RTL 仿真，单次运行用于版本比较。

## 原始构建复现

- 源码使用仓库 `third_party/coremark`，上游提交 `96a71e474305e2ba177bcc5427a46f5429582bc8`，Git tree `9d7856cde36bdb436c57c3ed51939794c93a226f`。移植和精简 main 位于 `script/release_v442`。
- Clang 和 LLD 23.1.5，LLVM 提交 `392dfff97d29b59d77e5cac6d4b6ef2585fe7117`。RISC-V GCC 15.2.0 提供 libgcc。链接器使用仓库共享的 `tools/ld.lld.exe`。
- 参数为 `-O3 -flto -march=rv32i_zmmul -mabi=ilp32 -mrelax`，启用 GP 松弛、定时器计数和 RAM 结果。完整参数见构建脚本。
- 原始镜像重新构建的 SHA-256 为 `d22119e8f839bdd5a2f3053b1dca564ba1d7e67819a30f9820bb380513044939`，与 `src/v4819/firmware/coremark.bin` 完全一致。
- 23.1.5 适配版的 `core_bench_list`、`core_bench_matrix`、`core_bench_state` 和 `core_state_transition` 均与原始函数机器码逐字节一致。main 因初始化变更而缩短。逐函数结果见 [比较数据](../tests/coremark/reference/functions.json)。

LLVM 官方发行包见 [LLVM 23.1.5](https://github.com/llvm/llvm-project/releases/tag/llvmorg-23.1.5)。本次使用 Windows x64 zstd 包，SHA-256 为 `b2be33385ddc86e83511417a060de927ae8b09d1f3017cc3cdce5c73cd5029d7`。

## 差异来源

LLVM 21.1.8 重编版为 342367 拍、328098 条退休指令，在 V4.8.29 上也得到相同结果。其三个计算函数长度分别为 2404、1108、840 字节，原始 LLVM 23.1.5 版本为 1684、1304、2312 字节。使用相同的仓库源码和构建参数，LLVM 21.1.8 与 23.1.5 生成了不同的计算代码。恢复 23.1.5 后复现了原始镜像。两个工具链生成的代码不能混作同一性能序列。

## 复现

先构建并回归三个版本，使各自的 Verilator 仿真程序存在。

```powershell
./build.ps1 -V4829
python -B script/release_v4829/test.py
./build.ps1 -V4830
python -B script/release_v4830/test.py
./build.ps1 -V4831
python -B script/release_v4831/test.py
python -B script/coremark_control.py
./script/build_coremark_control.ps1 -Llvm <LLVM-23.1.5的bin目录>
```

受控测试使用已固定哈希的镜像，日志保存在 `build/coremark_control/`，每版的结果保存在 `coremark_control.json`。版本总表优先使用这些结果。历史未核对记录标为 `historical_unverified`。未取得受控证据的 30/31 重编结果标为 `llvm21_rebuild_unmatched`。

逐函数字节及反汇编可用 `script/compare_coremark_functions.py` 检查。传入原始和适配构建目录，以及含 RISC-V GNU 工具的 `--tool-bin` 目录。使用 `--disassembly` 保存两份反汇编。
