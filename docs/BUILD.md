# 构建说明

## 源码组成

| 部分 | 来源 |
|---|---|
| 设备树 / 内核 / vendor blobs | [web1n 的 LineageOS 24 for elish](https://xdaforums.com/t/rom-unofficial-a17-elish-lineageos-24-for-xiaomi-pad-5-pro-wifi.4804913/) |
| ROM 框架与产品化 | [uwuAOSP](https://github.com/UwUAOSP)（[官网](https://uwuaosp.uwuniverse.org)） |
| AOSP / LineageOS | 上游 |

## 环境

- Ubuntu 24.04（WSL2 亦可，建议内存 ≥ 16GB、swap ≥ 24GB、磁盘 ≥ 300GB）
- `repo`、OpenJDK 21、全量构建约 6–8 小时

## 同步（17.0.184 发布清单）

```bash
mkdir -p ~/uwu && cd ~/uwu
repo init --repo-url=https://github.com/uwuAOSP/git-repo.git --repo-branch=main \
  --no-repo-verify -u https://github.com/uwuAOSP/platform_vendor_uwu-versions.git \
  -b main --git-lfs
repo sync -c -j4 --force-sync --force-checkout --no-clone-bundle --no-tags --prune
```

设备树放进 `device/xiaomi/elish`（来自 web1n 的仓库），本项目对其做的改动：

1. `AndroidProducts.mk` / `device.mk` 产品名改为 `uwu_elish`，继承 uwuAOSP 的产品配置
2. `lineage_elish.mk` → `uwu_elish.mk`，增加 `UWU_DEVICE_TYPE := tablet`
3. `BoardConfig.mk` 增加 `TARGET_KERNEL_CLANG_VERSION := r547379`
   （17.x 中 `LLVM_AOSP_PREBUILTS_VERSION` 未定义，内核会因 clang 路径为空而失败）
4. `BoardConfig.mk` 增加 `BUILD_BROKEN_PREBUILT_ELF_FILES := true`
   （Android 13 vendor 的 prebuilt 引用了新版平台已变更的符号）
5. 生成自建签名密钥替换 `build/make/target/product/security/` 下的 AOSP 公开密钥
6. `build/soong/scripts/gen_build_prop.py`：`ro.build.tags` / `ro.build.display.id` 固定输出 `release-keys`
7. `build/make/tools/releasetools/ota_from_target_files.py`：跳过旧内核的 VINTF 兼容性检查

## 编译

```bash
source build/envsetup.sh
lunch uwu_elish-cp2a-user
meow --plain -j8 otapackage
```

内存不足时把 `-j8` 降到 `-j4`（R8 阶段并行过高容易被 OOM 杀掉）。

## 生成刷机镜像

```bash
out/host/linux-x86/bin/build_super_image \
  out/target/product/elish/obj/PACKAGING/target_files_intermediates/uwu_elish-target_files \
  super.img
```

其余镜像在 target_files 的 `IMAGES/` 下：`boot.img`、`vendor_boot.img`、`dtbo.img`、
`vbmeta.img`、`vbmeta_system.img`。

## 已知坑

- soong 分析阶段很吃内存，swap 抖动时可能 30 分钟以上
- 磁盘不足会让 soong 直接 `SIGBUS`，注意留足空间
- `adb sideload` 在本机常卡在 46%，用 `fastboot flash super` 更可靠
