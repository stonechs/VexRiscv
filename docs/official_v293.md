# V2.9.3 配置与验证

在 V2.9.2 基础上恢复 `cmd.ready` 原始逻辑。原逻辑在命中设备就绪或地址未命中时置位。Load MEM→EX 快速旁路继续关闭，ALU 和写回缓冲旁路、两拍移位均保留。

## 布线对比

| 指标 | V2.9.2 | V2.9.3 |
|---|---:|---:|
| LUT | 1876 | 1810 |
| FF | 1199 | 1199 |
| ALU | 309 | 309 |
| BSRAM / DSP | 8 / 2 | 8 / 2 |
| Fmax | 26.596 MHz | 27.063 MHz |
| 27 MHz Setup 裕量 | -0.562 ns | +0.087 ns |

GW1NSR-4C，Gowin 1.9.11.03，27 MHz 约束。此次减少 66 LUT，Fmax 增加 0.467 MHz。每版布线一次，余量很小。尚未上板。

全量 Boot 和流水回归通过。生成 RTL 确认 ready 原始逻辑和 Load 快速旁路关闭，9 次定向 Load 依赖均正确停顿。

Dhrystone 100 次为 44020 拍。CoreMark 单次 CRC 通过，369106 拍，2.7092 CoreMark/MHz。使用 RV32I_Zmmul、`-O2 -flto`、链接松弛和 2 KiB 数据集，短测未达到官方 10 秒要求。

## Clang CoreMark

2026-12-18 使用 Clang/LLD 23.1.5 测试，RTL 配置保持 V2.9.3。Clang `-O2 -flto` 的 `.text` 超出 8 KiB 指令区 164 字节，改用 `-Os -flto` 后通过链接和 CRC。除法辅助函数来自 RISC-V GCC 15.2.0 的 libgcc。

| 编译器 | `.text` | `.rodata` | 周期 | CoreMark/MHz |
|---|---:|---:|---:|---:|
| GCC `-O2 -flto` | 6824 B | 788 B | 369106 | 2.7092 |
| Clang `-Os -flto` | 5252 B | 296 B | 458012 | 2.1834 |

原版 main 的 Clang 分数低 19.4%。两者优化级别不同，结果包含优化策略差异。均为 2 KiB 数据集单次 RTL 短测。

### 精简非计时区 main

针对单上下文、静态内存、固定性能测试参数，精简初始化、自动迭代和报告逻辑，保留种子检查、三项 CRC 校验和原始 `iterate`。精简后 Clang `-O2 -flto` 可装入指令区。

| Clang 版本 | `.text` | `.rodata` | 周期 | CoreMark/MHz |
|---|---:|---:|---:|---:|
| 原 main `-Os` | 5252 B | 296 B | 458012 | 2.1834 |
| 精简 main `-Os` | 4376 B | 264 B | 458016 | 2.1833 |
| 精简 main `-O2` | 7924 B | 752 B | 332445 | 3.0080 |

三组 CRC 均通过。精简 `-O2` 的 `.text` 尚余 268 B，`.rodata`、`.data`、`.bss` 共 2768 B。精简版仅适用于本固定配置的短测。

### Clang O3 + LTO

此前精简 main 的 `-O3 -flto` 加 GP 松弛时 `.text` 为 8216 B，超出指令 RAM 24 B。进一步精简非计时初始化，固定种子直接比较代替种子 CRC 运算，保留三项算法 CRC 校验。默认允许循环展开。

| 配置 | `.text` | 周期 | CoreMark/MHz |
|---|---:|---:|---:|
| O2 + GP | 7904 B | 332414 | 3.0083 |
| O3 + 禁止展开 | 6048 B | 322718 | 3.0987 |
| O3 + 禁止展开 + GP | 6020 B | 322707 | 3.0988 |
| **O3 + 允许展开，进一步精简 main** | **8024 B** | **322380** | **3.1019** |
| O3 + 允许展开 + GP | 7996 B | 322369 | 3.1020 |

### GP 链接松弛

普通链接松弛原已开启。额外启用 `--relax-gp`，在启动代码初始化 `gp` 并定义 `__global_pointer$`。反汇编确认生成了 GP 相对寻址。

| 配置 | `.text` | 周期 | CoreMark/MHz |
|---|---:|---:|---:|
| `--no-relax-gp` | 7924 B | 332445 | 3.0080 |
| `--relax-gp` | 7904 B | 332414 | 3.0083 |

GP 版本 CRC 通过，节省 20 B、减少 31 拍。复现使用 `./script/release_v293/test_coremark_clang.ps1 -GpRelax`。

```powershell
./script/release_v293/test_coremark_clang.ps1
./script/release_v293/test_coremark_clang.ps1 -Optimization Os
./script/release_v293/test_coremark_clang.ps1 -OriginalMain -Optimization Os
```

## 复现

```powershell
./build.ps1
./script/release_v293/test.ps1 -Boot
./script/harvard/test_v28_pipeline.ps1 -Generated build/v293_soc/generated
./script/release_v293/test_coremark.ps1
./script/release_v293/package_v293.ps1 -SkipBuild
```

V2.9.2 可用 `./build.ps1 -V292` 重建。明文布线网表位于 `build/v293_soc/netlist`，交付件见 [dist/V2.9.3](../dist/V2.9.3/README.md)。
