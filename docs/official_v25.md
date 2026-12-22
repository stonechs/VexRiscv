# V2.5 正式配置

2026-12-17。基于 V2.4 三级流水关闭静态分支预测和单项 RAS。保留分支目标预计算、执行级跳转修正、简单 ALU 和写回缓冲旁路。Load 仍等待写回。指令 RAM 为 8 KiB，数据 RAM 为两块原生 16 位 SP，共 4 KiB。

## 构建

    ./script/release_v25/build.ps1
    ./script/harvard/test_v25.ps1 -Boot
    ./script/release_v25/package_v25.ps1 -SkipBuild

构建使用相邻的 upstream，验证版本为 baf7dc82f855eddaf5b0a20a6802c526f127e38a。SBT 1.6.0 启动器应位于 build/sbt-launch-1.6.0.jar。Java 17、Gowin 和仿真工具路径见构建及测试脚本。

构建脚本在 build/v25_sbt 中准备私有上游副本，关闭译码预测并禁用 RAS。目标预计算及执行级校验结构保留。script/release_v25/scala 中保存 V2.5 使用的 SRC2 优先级选择和原生 SP 实现，构建时覆盖私有源码副本。

## 测量

GW1NSR-4C，Gowin V1.9.11.03 Education。27 MHz 约束下布线 Fmax 为 27.124 MHz，Setup 裕量为 +0.170 ns。SoC 使用 1695 LUT、309 ALU、1157 FF、8 BSRAM。单次布局布线的裕量较小。

100 次 Dhrystone 使用 V2.4 的选择性字符串内建预设，46,420 拍，约 1.2261 DMIPS/MHz。相对 V2.4，同频性能降低 6.89%。

| 独立 CPU 综合 | LUT | FF | ALU | BSRAM |
|---|---:|---:|---:|---:|
| V2.4 | 1293 | 540 | 236 | 2 |
| V2.5 | 1083 | 447 | 177 | 2 |

回归包含 Dhrystone、定向访存、下载器、JTAG 和主机测试。可选的 `-Boot` 使用 `VEX_VERIFY_SHORT_BOOT` 宏编译点灯汇编，将延时循环常量缩短至 0x1000，并将独立镜像加载到仿真 RAM。正式构建不定义该宏，保留 0x100000。

版本回归默认关闭波形。定位问题时运行 `./script/harvard/test_v25.ps1 -Waveform`，VCD 写入对应的 `build/v25-regression` 子目录。独立时序测试平台使用 `vvp <文件> +WAVEFORM` 开启记录。

交付件见 [V2.5](../dist/V2.5/README.md)。未进行单板验证。
