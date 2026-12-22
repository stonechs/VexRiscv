# V2.3 正式配置

三级流水，保留简单 ALU 到执行级以及写回缓冲的旁路。Load 依赖等待写回。同步寄存器堆、静态分支预测、单项 RAS 和取指时序优化保持启用。

指令 RAM 为 8 KiB，映射到 0x80000000–0x80001FFF。数据 RAM 为 4 KiB，映射到 0x80002000–0x80002FFF，采用单端口同步读写 SP。四个字节通道独立写使能。链接脚本将只读常量和数据放在数据 RAM。JTAG 镜像的偏移 0x2000 对应数据区。

## 构建和验证

```powershell
./script/jtag_port/build.ps1 -V23
./script/harvard/test_v23.ps1
./tests/dhrystone/build.ps1 -Iterations 50000 -V23
```

Dhrystone 使用 RV32I、O3、禁内联、字操作字符串及链接松弛。100 次 RTL 仿真为 52,019 拍，1.0941 DMIPS/MHz。与 V2.2 的 1.1178 相比下降约 2.1%。仿真覆盖字节和半字读写、加载器跨区与边界以及 USER1/USER2。预置 LED 程序在 RTL 仿真中完成首次翻转。可用 `./script/harvard/test_v23.ps1 -Boot` 复测，启动测试耗时较长。

Gowin GW1NSR-4C，27 MHz 约束，布线报告 Actual Fmax 25.734 MHz，setup slack -1.822 ns，未满足 27 MHz。此前记录的 27.029 MHz / 0.041 ns 未与交付位流对应报告核对，已更正。资源为 1830 LUT、402 ALU、1255 FF、10 BSRAM，其中 8 SP、2 SDPB。数据区四个字节通道各使用一块 SP，4 KiB 配置未减少 BSRAM 块数。单板配置 SRAM 校验通过，USER1 RAM 回读失败，原因仍在定位。

## 交付

见 [V2.3 交付件](../dist/V2.3/README.md)。使用 `./script/release_v23/package_v23.ps1` 可重新构建并打包到不存在的目录。V2.2 固件使用原链接布局，V2.3 固件需使用 split4k.ld。
