# V4.8.50 数据总线路由与算术诊断参数

基于 V4.8.49，增加可选的固定目标路由和有符号算术溢出诊断。默认保留多设备地址译码，溢出诊断关闭，维持原有软件行为。

## 参数

|参数|默认|行为|
|---|---|---|
|decodeDataAddress|true|启用原有 RAM、GPIO、定时器地址译码|
|fixedDataTarget|RAM|关闭译码时选择 RAM、GPIO 或 TIMER|
|checkArithmeticOverflow|false|启用时生成 io_arithmeticOverflow 诊断脉冲|

```powershell
./build.ps1 -V4850
./build.ps1 -V4850 -DisableDataAddressDecode -FixedDataTarget RAM -OutputDirectory ../experiments/v4850_fixed_ram
./build.ps1 -V4850 -DisableDataAddressDecode -FixedDataTarget GPIO -OutputDirectory ../experiments/v4850_fixed_gpio
./build.ps1 -V4850 -DisableDataAddressDecode -FixedDataTarget TIMER -OutputDirectory ../experiments/v4850_fixed_timer
./script/release_v4850/generate.ps1 -CheckArithmeticOverflow -OutputDirectory ../experiments/v4850_overflow
```

固定目标模式下所有 CPU 数据访问均送往所选目标。GPIO 和定时器仍使用地址位 4:2 选择内部寄存器。其他设备不可访问，地址可能别名或回绕。此模式适用于单目标系统或定向实验，默认多设备固件应保持译码开启。

溢出诊断仅观察完成执行的 ADD、ADDI、SUB 的有符号溢出。运算结果仍按 32 位回绕，不触发异常。输出位于生成的 MuraxJtag 模块，板级顶层未连接该诊断端口。需要在集成时接入监控才能保留对应硬件。


## 资源与时序

|配置|整机 LUT / FF / ALU|CLS|Fmax MHz|
|---|---:|---:|---:|
|默认多设备|827 / 238 / 45|561|27.023|
|固定 RAM 实验|810 / 231 / 45|553|26.680|

固定 RAM 实验关闭溢出诊断，采用独立目录完整综合和布线。GPIO 和定时器不可达，综合可裁去相关逻辑，因此 17 LUT 的差额包含外设裁剪。该实验有 1 个 Setup 失败端点，未满足 27 MHz。默认 CPU 综合为 538 LUT、108 FF、42 ALU。默认整机 8 BSRAM、2 DSP，27 MHz 下 Setup 和 Hold 失败端点均为 0，余量仅 0.023 MHz。

## 性能与验证

|基准|周期|退休指令|每 MHz|27 MHz 估算|Fmax 估算|
|---|---:|---:|---:|---:|---:|
|CoreMark 单次|260113|250881|3.8445|103.80|103.89|
|Dhrystone 100 次|38215|36213|1.4893 DMIPS|40.21 DMIPS|40.25 DMIPS|

CoreMark 单次仿真未满足正式 10 秒计分要求。固定目标模式不运行完整多设备基准。

[默认回归](regression_v4850.json) 共 25/25 通过，15 个阶段，耗时 202.935 秒。单元 15/15、集成 5/5、形式 3/3、静态 1/1、构建 1/1，失败和跳过均为 0。未启用 RTL 覆盖率插桩。

[定向结果](experiments_v4850.json) 覆盖 RAM、GPIO、TIMER 固定路由各 260、68、128 次事务，溢出诊断每种路由 7008 次，共 21024 次检查。诊断测试通过信号注入覆盖边界和随机值。

```powershell
./build.ps1 -V4850
python -B script/release_v4850/test.py
python -B script/release_v4850/test_options.py
python -B script/record_area.py V4.8.50=build/v4850_soc
python -B script/release_v4850/package.py
```

[历版资源与性能](area_performance.md) · [交付件](../dist/V4.8.50/README.md)
