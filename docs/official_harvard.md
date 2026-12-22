# V2.2 正式三级流水配置

2026-12-17 合入。采用独立 I/D RAM、三级流水、同步寄存器堆和完整数据旁路。保留目标地址预计算、静态分支预测、单项 RAS、取指 PC 独热选择、地址有效性比较后移，以及操作数和地址路径优化。预测请求仅在 Decode 前进时发送。JALR 和条件分支的 MEM→EX 旁路均保留。

## 构建

```powershell
./script/jtag_port/build.ps1 -V22
./script/harvard/test_fast_paths.ps1 -V22 -Generate
./tests/dhrystone/build.ps1 -Iterations 100 -V22
./tests/dhrystone/build.ps1 -Iterations 100 -V22 -ByteStrings
```

不传配置参数时，JTAG 构建也使用 V2.2 配置。`-Optimized` 仍可作为 `-V22` 的等价入口。Dhrystone 的 V2.2 预设使用 RV32I、GCC `-O3 -fno-inline -mrelax`，链接启用松弛并禁用 GP 松弛。默认使用字操作版 `strcpy` 和 `strcmp`，两指针对齐条件不满足时使用字节操作。`-ByteStrings` 用于复测字节基线。

## 已测结果

Gowin GW1NSR-4C，27 MHz 约束。正式构建在独立副本完成综合布线，Fmax 为 **25.361 MHz**，setup slack 为 −2.393 ns，尚未达到 27 MHz。资源为 1923 LUT、401 ALU、1254 FF、10 BSRAM，与此前 `firepred` 实验一致。

| Dhrystone 100 次 | RTL 周期 | DMIPS/MHz |
| --- | ---: | ---: |
| O3、禁内联、松弛、字操作 | 50919 | 1.1178 |
| O3、禁内联、松弛、字节操作 | 60219 | 0.9451 |

字操作版每 MHz 性能提高约 18.3%。两版分别退休 47516、57816 条指令，空洞分别为 3403、2403 拍。按 1757 次/秒每 DMIPS 换算。上述性能来自 RTL 仿真，尚未进行单板验证。主机字符串测试通过，反汇编确认字符串函数包含字访问且调用未内联。
