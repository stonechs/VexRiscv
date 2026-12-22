# Murax Tang Nano 4K V4.8.2

area 分支基于 V4.8.1 合入 rhs+diff。EX 级对需要加零的指令将加法器右输入清零，省去加法后选择 SRC1 的数据通路。BEQ、BNE 复用减法结果判零。保留三级流水、上升沿寄存器堆、WB 缓冲和原前递策略。未采用 fallread。

## 资源占用

| 指标 | V4.8.1 | V4.8.2 | 变化 |
|---|---:|---:|---:|
| CPU LUT | 937 | 916 | −21 |
| CPU FF | 336 | 336 | 0 |
| CPU ALU | 140 | 108 | −32 |
| 整机 LUT | 1413 | 1363 | −50 |
| 整机 FF | 575 | 575 | 0 |
| 整机 ALU | 196 | 162 | −34 |
| 整机 CLS | 1052 | 995 | −57 |
| 全局 Fmax（MHz） | 26.426 | 24.732 | −1.694 |

CPU 数据取自 Gowin 综合报告的 system_cpu 层级总计，含取指响应 FIFO 的 34 LUT、33 FF。CPU 另用 2 块 BSRAM 和 1 个 MULT36X36，后者占 2 个 DSP。整机数据取自布线报告，含 8 块 BSRAM 和 2 个 DSP。995 CLS 是整机占用。

器件 GW1NSR-LV4CQN48PC6/I5，Gowin Education 1.9.11.03，布局和布线均选 2。加法链的部分网表单元改名，CST 同步更新，原布局区域和 SDC 保持不变。**全局 Setup 未满足 27 MHz**。本版按资源优先保留，未上板。

## 验证与构建

| RTL 仿真 | 周期 | 按周期换算 |
|---|---:|---:|
| CoreMark 单次 | 269323 | 3.7130 CoreMark/MHz |
| Dhrystone 100 次 | 39616 | 短回归 |
| Dhrystone 50000 次 | 19850016 | 1.4336 DMIPS/MHz |

与 V4.8.1 的基准周期一致。写入与比较、乘移、移位穷举及 USER1 回读通过。额外验证通过四组随机相关程序、插入总线等待的逐周期对照、分支与跳转依赖及 USER2 状态读回。分数由仿真周期换算。

在仓库根目录运行 ./build.ps1 或 ./build.ps1 -V482 构建，运行 python -B script/release_v482/test.py 执行标准回归，运行 python -B script/release_v482/package.py 打包。定版输入位于 src/v482，采用生成后的 Verilog，Scala 生成器尚未同步。独立发布包内可在 Gowin 中打开 MuraxV4.8.2.gprj，报告位于 reports。
