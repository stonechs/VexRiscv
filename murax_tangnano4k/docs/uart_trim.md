# JTAG 版 UART 裁剪

2026-12-16，基于 V1.0.1 的两级流水、有旁路、同步寄存器堆、无注入级配置。

## 范围

移除 MuraxJtag 中的 UART 实例、端口、APB 映射和中断连接。原 UART 地址 0xF0010000 不再提供 UART 功能。保留 GPIO、定时器、调试邮箱和 JTAG。上游 MuraxConfig 仍包含 UART 配置数据，JTAG 版不会实例化 UART 硬件。独立的历史点灯工程保持原状。

## 验证

| 项目 | V1.0.1 | 裁剪后 |
| --- | ---: | ---: |
| LUT | 1771 | 1542 |
| ALU | 310 | 264 |
| FF | 1248 | 1010 |
| BSRAM | 6 | 6 |
| 布线 Fmax | 26.367 MHz | 26.575 MHz |

资源差值包含综合和布局布线变化。27 MHz 约束仍未满足。PR1014 时钟布线警告仍存在。

生成 RTL 无 UART 引用。JTAG 联合仿真、主机单测、Load 依赖 ADD 仿真通过。Dhrystone 100 次 RTL 自检通过，87,720 拍。历史两级和四级 ADD 测试在对应配置下通过。尚未进行单板下载或测量。

## 构建

在项目目录运行

```powershell
./script/jtag_port/build.ps1
./script/jtag_port/test.ps1
```

默认输出位于 `build/jtag_two_stage_no_injector_sync_no_uart/`。其他 JTAG 配置的输出也增加 `_no_uart` 后缀，避免覆盖历史构建。
