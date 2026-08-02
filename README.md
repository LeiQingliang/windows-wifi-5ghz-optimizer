# Windows 5GHz WiFi 安全优化器

[简体中文](README.md) | [English](README.en.md)

[![Offline safety QA](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/actions/workflows/ci.yml/badge.svg)](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/LeiQingliang/windows-wifi-5ghz-optimizer)](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

一个面向 Windows 10/11 的单文件管理员脚本：安全识别当前联网的物理无线网卡，把驱动公开的“首选频带”设为可唯一确认的“首选 5GHz”，在适用设备上关闭节能断电，并显示优化前后的连接与短时下载结果。

它不是“千兆加速魔法”。首选 5GHz 只是驱动连接偏好，不是锁频命令，也不能修复路由器、信号、无线干扰、运营商、硬件或协议本身的瓶颈。

## 下载与三步运行

请只从 [Releases](https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer/releases/latest) 下载版本化 ZIP，解压后不要修改两个 BAT 的文件名，也不要把不同版本混在一起。

1. 连接准备优化的 WiFi，并暂时断开有线网络和 VPN。
2. 双击 `WiFi_5GHz_OneClick_Optimizer.bat`，在管理员提示中点击“是”。
3. 等待 WiFi 短暂重连和最终结果弹窗；执行期间不要关闭窗口或关机。

脚本会自动申请管理员权限，无需打开设备管理器。结果弹窗包括：首选频带、电源设置、当前频段、链路速率、短时下载速度和同一 SSID 下的前后变化。

## 它会做什么

- 只选择 Windows 当前默认联网路径对应的已连接物理 WiFi 网卡。
- 同时校验接口 GUID、SSID、PnP 身份和驱动版本，写入前后重复确认。
- 只接受驱动枚举中唯一、明确表示“首选 5GHz”的值；无法确认就跳过。
- 仅在传统睡眠设备且能唯一确认 WMI 实例时关闭“允许计算机关闭此设备以节约电源”。
- 修改前持久化恢复记录；修改后安全重启网卡、等待原 SSID 恢复并回读校验。
- 失败时按事务记录进行比较并交换式回滚，不覆盖后来出现的第三方设置值。
- 仅在 Windows 判断为非计费、非漫游且路径仍是目标 WiFi 时进行短时下载样本。

## 它不会做什么

- 不修改全局 TCP 参数、DNS、路由器、组策略或与目标无关的注册表项。
- 不删除或安装驱动，不创建设备服务、计划任务、启动项或后台常驻程序。
- 不永久修改防火墙、安全软件、WDAC、AppLocker 或计算机/用户级 PowerShell 执行策略。启动器仅为本次子进程使用 `ExecutionPolicy Bypass`；这不会绕过 WDAC、AppLocker、受限语言模式或企业策略。
- 不上传配置或遥测；除可选的 Cloudflare 短时测速外，不主动访问网络。
- 不猜测厂商私有数值，不承诺支持所有网卡，也不承诺速度一定提升。

## 为什么安全失败比“强制成功”更重要

| 风险 | 处理方式 |
| --- | --- |
| 选错无线网卡 | 默认路由、物理介质、GUID、`netsh`、SSID、PnP ID 和驱动版本联合绑定 |
| 厂商枚举含义不一致 | 只接受唯一、可解释的 5GHz 偏好值；歧义时不写入 |
| UAC 前后文件被替换 | 管理员进程重新读取、校验并执行同一份字节 |
| 环境变量劫持 PowerShell/.NET | 提权前后双阶段清理，固定系统路径和模块目录 |
| 中途崩溃或断电 | 写前事务、`Attempted` 标记、启动时优先恢复 |
| 恢复覆盖后来设置 | 只允许“未变化”或“本事务新值 → 原值”，第三值拒绝覆盖 |
| 恢复脚本版本混用 | 恢复 BAT 固定绑定对应主 BAT 的 SHA-256 |

完整设计见 [架构](docs/ARCHITECTURE.md) 和 [威胁模型](docs/THREAT_MODEL.md)。

## 一键恢复

保持两个 BAT 来自同一个 Release、名称不变并位于同一文件夹，然后双击 `WiFi_5GHz_Emergency_Restore.bat`。

恢复只消费最近一次成功优化记录，不会在以后反复覆盖设置。如果上次操作被断电或强制关闭打断，请先使用原版本文件再次运行；详细步骤见 [恢复指南](docs/RECOVERY.md)。

## 电源选项与 Modern Standby

Modern Standby 设备会保守跳过“允许计算机关闭此设备以节约电源”。这是安全策略，不是遗漏：该设备模型的电源管理由系统和驱动协同控制，强行套用传统 WMI/注册表方法可能造成耗电或设备异常。

传统睡眠设备也只有在脚本能唯一确认对应 WMI 实例、原值和写后结果时才会修改；否则同样跳过。

## 测速与隐私

- 只有发生了安全变更且 Windows 报告网络不限流量时才尝试测速。
- 优化前后各最多下载 32 MiB，总量最多约 64 MiB。
- 测速期间持续验证相同网卡和 SSID，并用该网卡接收字节计数确认流量路径。
- 使用 `https://speed.cloudflare.com`；Cloudflare 会像普通网站一样看到公网 IP 和请求元数据。
- `%ProgramData%\WiFi5GOptimizerSafeV41\last-result.txt` 可能记录 SSID 和网卡名称，分享前必须脱敏。

短时结果容易受到测速服务器、路由、信号和瞬时负载影响，只适合本次前后参考，不代表宽带合同速率。

## 兼容性边界

设计目标是普通 Windows 10/11 桌面系统和 Windows PowerShell 5.1。实际能否修改取决于网卡驱动是否公开可安全识别的属性。

S 模式、ARM64、LTSC 特殊配置、已停止支持的 Windows 版本、企业 WDAC/AppLocker/受限语言策略、部分 USB/虚拟网卡及未知 OEM 本地化尚未获得充分实体测试。脚本会优先拒绝不确定修改。详见 [兼容性说明](docs/COMPATIBILITY.md)。

GitHub CI 运行在 Windows Server 2022/2025，只验证解析、启动链、模拟驱动、事务、回滚和精确字节合同；它不能代替真实 Windows 10/11 无线硬件测试。

## 校验下载文件

在 BAT 所在文件夹打开 PowerShell：

```powershell
Get-FileHash .\WiFi_5GHz_OneClick_Optimizer.bat -Algorithm SHA256
Get-FileHash .\WiFi_5GHz_Emergency_Restore.bat -Algorithm SHA256
```

`v4.1.1` 的正式哈希：

```text
AA49F19C12F71CAE92A016BEA0E390519F107FAC7E1679EBCB487BB5592135A1 *WiFi_5GHz_OneClick_Optimizer.bat
09BAECC2010972F5D6D73F8689F85807A77C1BB8981AB7B604E40B5A8FC477A9 *WiFi_5GHz_Emergency_Restore.bat
```

应同时对照同一 Release 的 `SHA256SUMS.txt`；ZIP 及全部载荷资产可对照 `RELEASE-ASSETS-SHA256.txt`。正式版本启用 GitHub 不可变 Release；安装 GitHub CLI 后还可运行 `gh release verify v4.1.1 -R LeiQingliang/windows-wifi-5ghz-optimizer` 验证发布证明。BAT 当前没有发布者数字签名；哈希能发现字节变化，但只有从可信页面独立获得的哈希或不可变发布证明才能帮助确认来源。

## 常见问题

### 为什么设置成功后仍连接 2.4GHz？

“首选”不是“仅允许”。如果路由器没有提供兼容的 5GHz、信号较弱或驱动认为 2.4GHz 更合适，最终仍可能选择 2.4GHz。请同时检查路由器的 5GHz SSID、距离、信道和终端能力。

### 为什么电源设置显示跳过？

通常是 Modern Standby，或脚本无法唯一确认安全的电源 WMI 实例。项目不会用未经确认的注册表替代方案强写。

### 为什么没有显示下载速度？

未发生设置变化、网络为计费/漫游、默认路径不是目标 WiFi、SSID 变化或测速路径无法确认时都会安全跳过。

### Windows 安全提示是否正常？

脚本需要管理员权限修改网卡驱动设置，因此会出现 UAC。项目 BAT 尚未代码签名，请从正式 Release 下载并核对 SHA-256；不应从网盘或重新打包站点运行。

## 开发与验证

人类可读源码位于 `src`，正式生成产物位于 `dist`。运行完整离线发布门禁：

```powershell
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Release.ps1
```

该门禁会确定性重建两个 BAT，并检查 PowerShell 5.1 AST、CRLF/无 BOM、CMD 行长、固定哈希恢复、提权 runner、环境投毒负对照、驱动枚举、事务回滚、网卡重启失败和计费网络门控。CI 不执行正式 BAT、不提权、不改网卡、不重启设备、不联网测速。

参见 [贡献指南](CONTRIBUTING.md)、[安全政策](SECURITY.md)、[支持说明](SUPPORT.md) 和 [发布流程](docs/RELEASING.md)。

## 许可证与免责声明

本项目按 [MIT License](LICENSE) 开源，按“现状”提供，不附带任何明示或默示担保。管理员脚本会修改网卡驱动公开设置并造成短暂断网；项目不保证性能、频段、兼容性或零风险，也不隶属于 Microsoft、任何网卡厂商、互联网运营商或 Cloudflare。
