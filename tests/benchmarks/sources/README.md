# 基准源码

- `coremark/upstream/` 保存 EEMBC CoreMark 上游源码及许可、校验文件，提交为 `96a71e474305e2ba177bcc5427a46f5429582bc8`。
- `coremark/` 保存裸机移植、启动代码和 main 生成工具。
- `dhrystone/` 保存 Dhrystone 源码、运行时和启动代码。
- `benchmark_timer.h` 提供两项基准共用的计时接口。

当前构建入口为 `script/build_coremark_control.ps1` 和
`script/release_v442/build_dhrystone.ps1`。历史版本的构建脚本与源码保留用于复现。
