# 刷机说明

## 前提

- 已解锁 Bootloader
- Windows 电脑，装好小米 USB 驱动（或用 Google USB Driver / 通用 ADB 驱动）
- 设备电量 > 30%

## 下载与合并

从 [Releases](../../releases) 下载最新版（`20261212-2part`）：

```
uwu_elish-17.0.184-elish-20261212.zip.part01
uwu_elish-17.0.184-elish-20261212.zip.part02
merge-parts.bat
```

把这三个文件放同一文件夹，双击 `merge-parts.bat`，脚本会合并出完整 zip 并自动校验 SHA256。
校验通过后解压 zip，解压目录里应包含：

```
super.img                 动态分区（system / system_ext / product / vendor / odm）
boot.img                  正常内核
boot_root_apatch.img      内置 APatch root 的内核
vendor_boot.img           vendor_boot（内含 recovery）
dtbo.img                  dtbo
vbmeta.img                vbmeta
vbmeta_system.img         vbmeta_system
flash-17.0.184.bat        刷机脚本
README.txt                说明
APatch_*.apk              APatch 管理器
相机_*.apk                谷歌相机（可选安装）
```

## 一键刷机

1. 平板关机
2. 按住 **音量下 + 电源** 进入 fastboot 模式
3. 双击 `flash-17.0.184.bat`
4. 按提示输入：

   - **是否清除数据**
     - 从 MIUI / HyperOS 刷入：输入 `y`
     - 从 17.0.181 或其他类原生系统刷入：可先输 `n`，开机异常再重刷并选 `y`
   - **是否擦除 FRP（恢复出厂保护）**
     - 一般不需要，直接回车
     - 多次恢复出厂 / 换账号 / 提示需要原账号验证时选 `y`（不删数据）
   - **是否需要 root（APatch）**
     - 需要：`y`，刷入 `boot_root_apatch.img`
     - 不需要：`n`，刷入 `boot.img`

5. 等待完成，自动重启。首次开机 5–10 分钟。

脚本会先校验机型：只有 `elish` 或 `enuma` 才会继续，其他机型直接退出。

## 手动刷机

```bat
fastboot --set-active=a
fastboot erase frp
fastboot flash boot boot.img
fastboot flash vendor_boot vendor_boot.img
fastboot flash dtbo dtbo.img
fastboot flash vbmeta vbmeta.img
fastboot flash vbmeta_system vbmeta_system.img
fastboot reboot fastboot
fastboot flash super super.img
fastboot -w
fastboot reboot
```

`fastboot erase frp` 按需保留；需要 root 时把 `boot.img` 换成 `boot_root_apatch.img`；
不需要清数据时去掉 `fastboot -w`。

## APatch root

刷入 `boot_root_apatch.img` 后：

1. 安装压缩包内的 `APatch_*.apk`
2. 打开 APatch，按提示设置超级密钥
3. 授权需要 root 的应用

想切回无 root：重跑脚本，root 选 `n` 即可（数据不受影响）。

## 常见问题

| 现象 | 处理 |
|---|---|
| 脚本提示未检测到设备 | 换 USB 口/线；设备管理器里更新 Android Bootloader Interface |
| `fastboot flash super` 很慢 | 正常，约 5GB，切勿拔线 |
| 刷完进 recovery / fastboot | 多半没清数据，重刷并选 `y` |
| 开机卡 logo | 确认机型是 elish / enuma；确认已清数据 |
| 想退回 MIUI | 用小米官方线刷包重新刷入 |
## 如果脚本提示「检测不到设备 / 找不到 fastboot.exe」

脚本会自动查找 `fastboot`（脚本目录 → `platform-tools\` → PATH）并等待 60 秒。仍然失败时：

1. 下载 <https://dl.google.com/android/repository/platform-tools-latest-windows.zip>，解压后把 `fastboot.exe` 放到脚本同一目录；
2. 确认平板在 fastboot 模式（关机后按住 音量下 + 电源，屏幕显示 `FASTBOOT`）；
3. 设备管理器里应有 `Android Bootloader Interface`，没有就装小米 USB 驱动 / Google USB Driver；
4. 换数据线、换主板后置 USB 口，退出手机助手类软件；
5. 若设备还在系统里（adb 能连），先 `adb reboot bootloader`。