# V5.0.2

## 变更

关闭静态 B/J 预测。分支及跳转在执行级计算并重定向取指，保留异常重定向。

## 修复

暂无独立功能修复。

## 已知问题

跳转增加流水线清空次数。全局 Fmax 低于板级 27 MHz。

## 实测

|指标|V5.0.2|
|---|---:|
|CPU LUT / FF / ALU|559 / 123 / 45|
|整机 LUT / FF / ALU|929 / 253 / 50|
|CLS|582|
|BSRAM / DSP|8 / 2|
|Fmax|23.705 MHz|
|sys_clk Setup TNS / 端点|−310.962 ns / 59|
|CoreMark 周期 / 每 MHz|282495 / 3.5399|
|Dhrystone 100 次周期 / DMIPS/MHz|41315 / 1.3776|

较 V5.0.1 减少 8 CLS。回归 15/15 组通过。未采集覆盖率。RTL SHA-256 为 `50c5ae3a7087f2f418b86e3f7ef34594ed96d155fcb9e1e387e7c6fb4c7213bf`。

报告位于 `build/v502_soc/impl/` 和 `D:/CodexWork/Vex/experiments/fazy_v502_regression/summary.json`。

仓库内回归摘要见 [V5.0.2 报告](fazy_reports/v502.json)。
