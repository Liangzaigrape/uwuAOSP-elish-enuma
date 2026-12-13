# uwuAOSP for Xiaomi Pad 5 Pro (elish / enuma)

非官方 **uwuAOSP 17.0.184**（Android 17）构建，适用于小米平板 5 Pro（`elish` / `enuma`）。

基于 [web1n 的 LineageOS 24 for elish](https://xdaforums.com/t/rom-unofficial-a17-elish-lineageos-24-for-xiaomi-pad-5-pro-wifi.4804913/) 设备树，
配合 [uwuAOSP](https://github.com/UwUAOSP) 的 manifest 编译，内置 GMS、保留第三方触控笔支持。

---

## 版本信息

| 项目 | 值 |
|---|---|
| Android | 17 |
| ROM | uwuAOSP 17.0.184 |
| 构建日期 | 2026-12-12 |
| Build ID | `CP2A.260605.016 release-keys` |
| 安全补丁 | 2026-12-05 |
| 设备 | elish / enuma（小米平板 5 Pro） |
| SELinux | Enforcing |

## 特性

- ✅ 完整 GMS（GmsCore、Play 商店、SetupWizard、WebView）
- ✅ 第三方触控笔支持（`org.lineageos.pad_parts`，设置 → 小米平板设置）
- ✅ `release-keys` 签名（自建密钥，非 AOSP 公开 testkey）
- ✅ 可选 APatch root（刷入 `boot_root_apatch.img`，压缩包内附 APatch APK）
- ✅ 相机使用 LineageOS Aperture，另附谷歌相机（GCam）APK
- ❌ 不含 MIUI 相机（原因见下方「已知问题」）

## 下载

前往 [Releases](../../releases) 下载最新版（`20261212-2part`）：

- `uwu_elish-17.0.184-elish-20261212.zip.part01` / `.part02` — 刷机包 2 个分卷
- `merge-parts.bat` — 合并脚本（自动合并并校验 SHA256）
- `checksums-split.sha256` — 分卷 SHA256

> 2 个分卷与 `merge-parts.bat` 放同一文件夹，双击脚本合并出完整 zip；
> 合并后 SHA256：`7a3a4ec233f9025b737a7ca72f6252898ac553157444eefd1852d117e05d9911`

合并后的 zip 内含：分区镜像（`super` / `boot` / `boot_root_apatch` / `vendor_boot` / `dtbo` / `vbmeta*`）、
`flash-17.0.184.bat`、`README.txt`、APatch APK、GCam APK。

## 刷机

详见 [docs/INSTALL.md](docs/INSTALL.md)。简要步骤：

1. 解锁 Bootloader，关机后按住 **音量下 + 电源** 进入 fastboot
2. 用 `merge-parts.bat` 合并分卷，校验通过后解压
3. 解压目录里双击 `flash-17.0.184.bat`
4. 按提示选择：是否清数据、**是否擦除 FRP**、是否需要 root

> 从 MIUI / HyperOS 刷入**必须清除数据**；从 17.0.181 升级可保留数据（签名相同）。
> 如果脚本提示「检测不到设备 / 找不到 fastboot.exe」，请把 platform-tools 里的 `fastboot.exe` 放到脚本同目录，或参考 [releases/20261212.md](releases/20261212.md) 的排查步骤。
> 机型校验仅允许 `elish` / `enuma`。

## 已知问题

- **不含 MIUI 相机**：MIUI 相机依赖 `/vendor/lib64` 下的私有 native 库（`libmialgoengine.so` 等）
  与 MIUI 的相机 ID 映射（`persist.vendor.camera.mi.module.info` 在本机为 `back_main=none`），
  在 AOSP 上无法稳定工作，因此本版移除，改用 Aperture；压缩包内另附 GCam APK。
- 首次开机会先优化应用，5–10 分钟属正常。

## 构建说明

见 [docs/BUILD.md](docs/BUILD.md)。

## 致谢

- **[web1n](https://xdaforums.com/t/rom-unofficial-a17-elish-lineageos-24-for-xiaomi-pad-5-pro-wifi.4804913/)** —
  提供了 elish 的 LineageOS 24 设备树与内核，本构建的源码基础
- **[uwuAOSP](https://github.com/UwUAOSP)**（[官网](https://uwuaosp.uwuniverse.org)）—
  优秀的 AOSP 衍生项目，提供了本构建使用的 manifest 与产品化方案
- **LineageOS / AOSP / Xiaomi** — 上游代码与驱动

## 免责声明

本项目为非官方个人构建，与小米、LineageOS、uwuAOSP 官方均无关联。
刷机有风险，可能导致数据丢失或设备损坏，**风险自负**。刷机即视为同意自行承担后果。
