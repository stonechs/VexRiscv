# Murax V4.5.3

基于 V4.5.2，CoreMark 和 Dhrystone 正式固件启用 GP 链接松弛。启动代码初始化 x3，GP 位于 4 KiB 数据 RAM 中点。CPU RTL、JTAG 和板级约束保持不变。

运行 ./build.ps1 -V453 构建 RTL、位流和固件。仅生成 RTL 和固件使用 -GenerateOnly。运行 ./script/release_v453/test_benchmarks.ps1 仿真 Dhrystone 100 次和 CoreMark 单次。

资源及布线结果见 script/release_v453/resources.md。未进行新的板级验证。
