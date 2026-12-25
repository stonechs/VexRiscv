# V5.0.4

## 变更

移除 CSR 插件、CSR 读写数据通路与控制。CSR 和机器环境指令不再提供原有语义。

## 修复

暂无独立功能修复。

## 已知问题

软件需避免使用 CSR、MRET 和机器陷阱机制。全局 Fmax 低于板级 27 MHz。

## 资源与时序

|指标|V5.0.4|
|---|---:|
|CPU LUT / FF / ALU|475 / 100 / 45|
|整机 LUT / FF / ALU|843 / 230 / 50|
|CLS|538|
|BSRAM / DSP|8 / 2|
|Fmax|24.551 MHz|
|sys_clk Setup TNS / 端点|−270.939 ns / 72|
|CoreMark 周期 / 每 MHz|282495 / 3.5399|
|Dhrystone 100 次周期 / DMIPS/MHz|41315 / 1.3776|

较 V5.0.3 减少 19 CLS。RTL SHA-256 为 `cadb6fec437becba022793c70849e1f1e2076e2312d6e571ead2eb3a0b989848`。

合法 CSR、ECALL、EBREAK、MRET 编码不再执行系统操作。未定义指令可能写寄存器或跳转，软件须使用支持的指令集。

回归 20/20 组通过，失败和跳过均为 0。检查耗时 84.94 秒，未包含编译准备和 FPGA 构建。系统指令定向检查覆盖 49155 个编码。未采集覆盖率。详见 [回归摘要](fazy_reports/v504.json)。
