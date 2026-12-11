# 更新日志

## 20261212 — uwuAOSP 17.0.184 (elish / enuma)

### 系统
- 基于 uwuAOSP `uwu-17.0` 17.0.184（Android 17）
- Build ID：`CP2A.260605.016 release-keys`
- 安全补丁：2026-12-05
- SELinux：Enforcing

### 特性
- 内置完整 GMS（GmsCore / Play 商店 / SetupWizard / WebView）
- 保留第三方触控笔支持（`org.lineageos.pad_parts`）
- 使用自建密钥签名（`release-keys`），非 AOSP testkey
- 可选 APatch root（`boot_root_apatch.img` + APatch APK）
- 相机为 LineageOS Aperture，另附谷歌相机（GCam）APK

### 更新
- 跟进 uwuAOSP 17.0.184：Moment 改进、uwuTWSSpace、自定义字体、Updater 重写、
  SystemUI 与 Keybox 修复等
- 刷机脚本新增「擦除 FRP」选项（不删数据，仅清恢复出厂保护标记）
- 发布改为 2 个分卷 + `merge-parts.bat`（自动校验 SHA256）

### 刷机
- 分区镜像：`super` / `boot` / `boot_root_apatch` / `vendor_boot` / `dtbo` / `vbmeta`
- `flash-17.0.184.bat`：机型校验（`elish` / `enuma`）、可选清数据、可选擦 FRP、可选 APatch root

## 20261105 — uwuAOSP 17.0.181 (elish / enuma)

首个公开版本。

### 系统
- 基于 uwuAOSP `uwu-17.0`（Android 17）构建
- Build ID：`CP2A.260605.016 release-keys`
- 安全补丁：2026-10
- SELinux：Enforcing

### 特性
- 内置完整 GMS（GmsCore / Play 商店 / SetupWizard / WebView）
- 保留第三方触控笔支持（`org.lineageos.pad_parts`）
- 使用自建密钥签名（`release-keys`），非 AOSP testkey
- 相机为 LineageOS Aperture

### 变更
- 修复「设置 → 关于本机」Build 号显示 `test-keys` 的问题
- 移除 MIUI 相机

### 刷机
- 提供分区独立镜像与 `flash.bat`：机型校验、可选清数据、可选 APatch root
