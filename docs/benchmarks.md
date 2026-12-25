# 基准测试源码与构建

CoreMark 上游源码位于 `third_party/coremark/`，来自 [EEMBC CoreMark](https://github.com/eembc/coremark) 提交 `96a71e474305e2ba177bcc5427a46f5429582bc8`。源码、上游 README、校验文件和包含可接受使用条款及 Apache 2.0 许可的上游 LICENSE 按原始字节保存。裸机移植位于 `script/release_v28/coremark/`，V2.9.3 的精简 main 与编译脚本位于 `script/release_v293/`。构建时生成 main 副本，上游源码保持原样。

Dhrystone 2.1 源码、启动代码、链接脚本、运行时和编译脚本位于 `script/release_v442/`。正式预设为 `-V26`，使用 RV32I_Zmmul、GCC O3、禁内联、链接松弛、字字符串处理及 `strcpy/strcmp` 内建。

## 构建

```powershell
./script/build_benchmarks.ps1
./script/build_benchmarks.ps1 -CoreMarkCompiler Gcc -DhrystoneIterations 100
./script/release_v293/test_coremark_clang.ps1
./script/release_v293/test_coremark.ps1
```

默认 Clang CoreMark 使用 RV32I_Zmmul、`-O3 -flto -mrelax`、LLD 链接松弛，默认关闭 GP 松弛。启用 GP 使用 `-GpRelax`。除法辅助函数由 RISC-V GCC 的 libgcc 提供。GCC CoreMark 的历史正式预设使用 `-O2 -flto` 和链接松弛，具体参数见对应构建脚本。

CoreMark 使用固定 2 KiB 数据集、单次迭代和 CRC 校验，结果用于 RTL 配置对比，未满足官方 10 秒运行要求。Dhrystone 生成 100 次和 50000 次镜像。所有生成物位于 `build/`。工具链路径与验证记录见 [environment.md](environment.md)。

V4.8.29–31 的受控复测见 [Dhrystone 一致性](dhrystone_control.md) 和 [CoreMark 一致性](coremark_control.md)。
