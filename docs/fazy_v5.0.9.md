# V5.0.9 全面提前译码与 RV32E 对照

本地标签 `fazy-v5.0.9`，基线为 `fazy-v5.0.8`。保留 RV32I + Zmmul 和 DSP 输出寄存器作为默认配置。按本次 Gowin 布线结果，它占用的 CLS 最少。1 CLS 的差异很小，尚不能证明在其他布局下也能节省面积。

## 变更与修复

- Decode 产生操作数选择、加减与比较、逻辑 LUT 选择、乘移、分支类型、访存、寄存器使用和写回控制。控制与指令在 EX 停顿时同步保持。EX 无需重建主操作码，直接用共享的 funct3 位选择分支条件、乘法子类型和访存宽度。
- MEM 只保留待读取标志。Store 在 EX 接受命令时完成。所有有效写回在 MEM 可用，加载仍按总线响应和 isFiring 判定。两种写回方式都保留。
- 新增 `-Rv32e`，寄存器堆改为 16×32，两路旁路比较和写地址改用 4 位。沿用无异常配置，对使用 x16–x31 的保留编码屏蔽写回、访存和跳转，不触发非法指令异常。立即数和移位量仍保留全部有效位。
- 修复 Gowin 自动将 16×32 寄存器堆展开成 FF 的问题。使用 `syn_ramstyle=block_ram` 后，两份同步读副本仍各占 1 块 SDPB。自动推断实验为 1375 LUT、754 FF、1145 CLS、6 BSRAM，强制块 RAM 后为 856 LUT、210 FF、545 CLS、8 BSRAM。
- 修复 RV32E CoreMark 在 -O3 下超出 8 KiB 的问题。仅压缩 main 的计时前初始化。

## 面积、时序与性能

|配置|CPU LUT / FF / ALU|整机 LUT / FF / ALU|CLS|Fmax MHz|CoreMark/MHz|CoreMark 按 Fmax 折算|DMIPS/MHz|
|---|---:|---:|---:|---:|---:|---:|---:|
|V5.0.8 I，DSP|480 / 68 / 45|849 / 198 / 50|537|25.725|3.5399|91.06|1.3776|
|V5.0.9 I，DSP|494 / 81 / 45|858 / 211 / 50|536|26.406|3.5399|93.47|1.3776|
|V5.0.9 I，外部|484 / 112 / 45|846 / 242 / 50|539|25.984|3.5399|91.98|1.3776|
|V5.0.9 E，DSP|497 / 80 / 45|856 / 210 / 50|545|28.006|3.5085|98.26|1.3019|
|V5.0.9 E，外部|485 / 111 / 45|844 / 241 / 50|539|22.831|3.5085|80.10|1.3019|

CPU 取综合报告 system_cpu 与乘移子模块合计，整机取布线报告。四种配置均生成比特流，使用 8 块 BSRAM、2 个 DSP。器件 GW1NSR-LV4CQN48PC6/I5，布局选项 2，布线选项 1。

|V5.0.9 配置|sys_clk Setup TNS ns|违例端点|Hold TNS ns / 违例端点|
|---|---:|---:|---:|
|I，DSP|−63.039|43|0 / 0|
|I，外部|−135.898|51|0 / 0|
|E，DSP|−15.698|24|0 / 0|
|E，外部|−398.368|58|0 / 0|

**四种配置均未通过所有约束。** E 的 DSP 模式全局频率超过 27 MHz，数据 RAM 输出至指令 RAM 地址仍受 34.5 ns 的 set_max_delay 约束，最差裕量为 −1.206 ns。Fmax 折算只表示理论分数，未列 27 MHz 实板分数。

## 81 个 CPU FF 的去向

|默认配置|V5.0.8|V5.0.9|
|---|---:|---:|
|Fetch PC 和 EX PC|22|22|
|EX 指令有效负载及主操作码|29|25|
|独立的 EX 控制|0|19|
|MEM 的 rd、funct3、写回有效|9|9|
|MEM 的就绪、访存和存储状态|3|1|
|取指启动、递增及两级有效位|4|4|
|DSP 高低字选择|1|1|
|合计|68|81|

根据布线网表 DFF 实例统计。指令低 7 位已被综合删除。高 25 位在不同格式下复用为 U 型立即数、寄存器编号、偏移和子操作，不能按寄存器编号的缩短量直接扣减。MEM 复用省下 2 FF，合计净增 13 FF。外部写回用 32 位数据寄存器替代 1 位高低字选择，多 31 FF。

另做了一组仅用于面积估计的 RTL 综合实验，用逻辑选择码推导位运算使能，用源操作数选择码推导 Store。CPU 降至 490 LUT / 79 FF / 45 ALU，整机为 857 LUT / 209 FF / 50 ALU，Fmax 为 26.414 MHz，但 CLS 从 536 增至 541。未纳入正式配置，未对该实验跑分。

## 固件与计时区检查

CoreMark 使用 Clang 23.1.5、-O3、LTO 和单次迭代，Dhrystone 使用 GCC 15.2.0、-O3 和 100 次迭代。两种架构均保留 Zmmul，E 使用 ILP32E，不能直接运行通用 ILP32 固件。

|CoreMark .text|原初始化|精简初始化|节省|8 KiB 剩余|
|---|---:|---:|---:|---:|
|RV32I|8012 B|7688 B|324 B|504 B|
|RV32E|8392 B|8060 B|332 B|132 B|

`BENCH_COMPACT_MATRIX_INIT` 让 core_init_matrix 的长度从一次局部 volatile 读取获得，限制编译器对初始化循环的展开。长度仍为 666 字节，种子、工作区、计时调用、iterate 和三项 CRC 校验均保留。原 E 固件因超出 200 字节无法正式链接，使用放宽地址范围的诊断链接检查反汇编。正式版使用原 8 KiB 链接脚本。

对比 E 的两份反汇编，core_bench_list、core_bench_matrix、core_bench_state 和 core_state_transition 共 1570 条指令的机器码一致。main 两次读计时器之间含边界共 94 条静态指令，其中 17 条只有栈偏移变化。I 的默认固件与 V5.0.8 的 SHA-256 一致，另用精简初始化构建的 I 固件在两种写回模式下的周期与退休指令数也一致。

|架构，两种写回模式结果相同|CoreMark 周期 / 退休|Dhrystone 周期 / 退休|
|---|---:|---:|
|RV32I|282495 / 250881|41315 / 36213|
|RV32E|285025 / 253313|43717 / 38615|

这些数据来自 RTL 短测，未做实板验证或代码覆盖率统计。相同写回模式下，E 只少 1 FF，未节省块 RAM，DSP 模式多 9 CLS，外部模式 CLS 不变。建议保留 I 作为面积优先的默认方案。

## 构建与回归

在本标签工作树根目录运行以下命令。已有 impl 的目录会被保护，已有产物可直接运行测试。E 构建会自动生成 -O3 固件。

```powershell
./script/release_fazy/build.ps1 -Version 5.0.9
./script/release_fazy/build.ps1 -Version 5.0.9 -DspOutputReg 0
./script/release_fazy/build.ps1 -Version 5.0.9 -Rv32e
./script/release_fazy/build.ps1 -Version 5.0.9 -Rv32e -DspOutputReg 0

python -B script/release_fazy/test_dsp.py
python -B script/release_fazy/test_dsp.py --dsp-output-reg 0
python -B script/release_fazy/test_dsp.py --rv32e
python -B script/release_fazy/test_dsp.py --rv32e --dsp-output-reg 0
foreach ($soc in 'v509_soc','v509_ext_soc','v509_e_soc','v509_ext_e_soc') {
    python -B script/release_fazy/benchmark.py "build/$soc"
}
```

[回归及实现记录](fazy_reports/v509.json) 包含 RTL、固件哈希及统计。I 两种模式通过静态、编译、单元、JTAG 和端到端测试。首次测试适配遗漏时钟或依赖，修正后通过，首次并行编译内存不足，串行重试通过。E 的两种模式通过译码停顿、保留寄存器、访存、分支、运算、写回和两项基准测试，未单独重复 I 的完整 JTAG 回归。
