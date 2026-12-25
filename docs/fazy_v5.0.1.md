# V5.0.1

## 变更

删除 RAS 寄存器、返回地址预测和匹配逻辑。JALR 使用实际操作数计算目标。保留静态 B/J 预测。

## 修复

暂无独立功能修复。

## 已知问题

返回指令增加跳转清空。全局 Fmax 低于板级 27 MHz。

## 实测

|指标|V5.0.1|
|---|---:|
|CPU LUT / FF / ALU|578 / 123 / 45|
|整机 LUT / FF / ALU|944 / 253 / 50|
|CLS|590|
|BSRAM / DSP|8 / 2|
|Fmax|25.950 MHz|
|sys_clk Setup TNS / 端点|−132.124 ns / 44|
|CoreMark 周期 / 每 MHz|261142 / 3.8293|
|Dhrystone 100 次周期 / DMIPS/MHz|39416 / 1.4440|

较 V5.0.0 减少 15 CLS。回归 12 项单元、11 项集成、静态和仿真构建检查通过。未采集覆盖率。RTL SHA-256 为 `d66843c8cced7812fbdf7b1cf3a7ceb96014f6f93eba80c19a23dc1762ae2e64`。

报告位于 `build/v501_soc/impl/` 和 `D:/CodexWork/Vex/experiments/fazy_v501_regression/regression_report.md`。

仓库内回归摘要见 [V5.0.1 报告](fazy_reports/v501.md)。
