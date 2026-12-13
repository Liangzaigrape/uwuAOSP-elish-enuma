# uwuAOSP 17.0.184 (elish) 刷机说明

版本：17.0.184-20261210-UNOFFICIAL-LiangzaiGrape-elish
Build 号：CP2A.260605.016 release-keys
构建类型：user / release-keys / UNOFFICIAL
安全补丁：2026-12-05
支持机型：elish（小米平板 5 Pro）、enuma
签名：与 17.0.181 相同的自建密钥（可直接保留数据升级）

## 文件说明

| 文件 | 分区 / 用途 | 大小 |
|---|---|---|
| super.img | super（动态分区：system / system_ext / product / vendor / odm） | 4.9 GB |
| boot.img | boot（正常内核） | 192 MB |
| boot_root_apatch.img | boot（已内置 APatch root） | 192 MB |
| vendor_boot.img | vendor_boot（内含 Lineage Recovery） | 96 MB |
| dtbo.img | dtbo | 32 MB |
| vbmeta.img | vbmeta | 8 KB |
| vbmeta_system.img | vbmeta_system | 4 KB |
| APatch_11307_*.apk | APatch 管理器（装它来管理 root） | 7 MB |
| 相机_9.2.113.*.apk | MIUI 相机 APK（可选安装） | 403 MB |
| flash-17.0.184.bat | 刷机脚本 | — |

> 本 ROM 为 A/B + vendor_boot 方案，recovery 打包在 vendor_boot.img 里，没有单独的 recovery.img，刷 vendor_boot 即更新 recovery。
> 进入 recovery：系统内 `adb reboot recovery`；fastboot 下 `fastboot reboot recovery`；关机状态按住 音量上 + 电源。

## 使用方法

1. 解锁 Bootloader
2. 关机后按住 **音量下 + 电源** 进入 fastboot 模式
3. 双击 `flash-17.0.184.bat`
4. 按提示输入：
   - 是否清除数据：`y` 清除 / `n` 保留（直接回车 = 保留）
   - 是否擦除 FRP：`y` 擦除 / `n` 不擦（直接回车 = 不擦）
   - 是否需要 root：`y` 刷 `boot_root_apatch.img` / `n` 刷 `boot.img`（直接回车 = 不 root）

## 关于 FRP（恢复出厂保护）

- FRP 分区保存「恢复出厂保护」状态。多次恢复出厂、换账号、从 MIUI 刷入后提示需要原账号验证时，需要擦除 FRP 才能正常进入系统。
- 擦除 FRP **不会删除用户数据**，也不影响日常使用，只是清掉恢复出厂保护标记，指纹，密码设置相关有问题的也需要擦除。
- 脚本选 `y` 会在刷机前执行 `fastboot erase frp`；失败时只提示、不中断刷机。

## 关于 root（APatch）

- 选 `y` 刷入 `boot_root_apatch.img`，开机后安装 `APatch_11307_*.apk`，按 APatch 提示设置超级密钥即可获得 root。
- 选 `n` 刷正常 `boot.img`，系统保持无 root。
- 想从 root 切回无 root：重新运行脚本、root 选 n 即可（数据不受影响）。

## 清除数据说明

- 从 **MIUI / HyperOS** 刷入：**必须选 y**，否则大概率无法开机
- 从 17.0.181 或其他类原生系统刷入：可以先选 n，开机异常再重新刷并选 y
- 清除数据会删除内部存储全部内容，请先备份
- 从 17.0.181 升级到本版：签名相同，可以直接选 n 保留数据

## 手动刷入（等价命令）

```bat
fastboot --set-active=a
fastboot erase frp						(可选，不需要可删除)
fastboot flash boot boot_root_apatch.img	(不需要 root 则用 boot.img)
fastboot flash vendor_boot vendor_boot.img
fastboot flash dtbo dtbo.img
fastboot flash vbmeta vbmeta.img
fastboot flash vbmeta_system vbmeta_system.img
fastboot reboot fastboot
fastboot flash super super.img
fastboot -w								(需要清数据时才执行)
fastboot reboot
```

## 常见问题

- **脚本提示未检测到设备**：检查驱动、换 USB 口/线，或在设备管理器里更新 Android Bootloader Interface
- **刷 super 很慢**：正常，约 5GB，期间不要拔线
- **首次开机很久**：5–10 分钟正常，会先优化应用
- **刷完仍进 recovery/fastboot**：多半是没清数据，重新运行脚本并选 y
- **想换回无 root**：重跑脚本，root 选 n
## 常见问题：检测不到设备 / 找不到 fastboot.exe

如果脚本提示「找不到 fastboot.exe」或「60 秒内没有检测到 fastboot 设备」：

1. **没有装 platform-tools**：下载
   https://dl.google.com/android/repository/platform-tools-latest-windows.zip
   解压后把 `fastboot.exe` 放到刷机脚本同一文件夹（或把 platform-tools 加入 PATH），再运行脚本。
2. **设备没在 fastboot 模式**：关机后按住 音量下 + 电源，屏幕出现 FASTBOOT 字样。
3. **驱动问题**：设备管理器里应有 "Android Bootloader Interface"；没有就安装小米 USB 驱动或 Google USB Driver。
4. **线/口问题**：换支持数据传输的 USB 线，优先插主板后置 USB 口；退出手机助手类软件。
5. 如果设备还在系统里（adb 能连），先执行 `adb reboot bootloader`。