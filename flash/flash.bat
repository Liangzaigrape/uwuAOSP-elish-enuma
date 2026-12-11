@echo off
chcp 936 >nul
setlocal EnableDelayedExpansion
title uwuAOSP 17.0.184 (elish) 刷机脚本
cd /d "%~dp0"

echo ============================================================
echo   uwuAOSP 17.0.184   elish / enuma
echo   版本: 17.0.184-20261210-UNOFFICIAL (user / release-keys)
echo ============================================================
echo.
echo 刷机前请确认:
echo   1. Bootloader 已解锁
echo   2. 设备已进入 fastboot 模式（关机后按住 音量下 + 电源）
echo   3. 数据线连接正常，驱动已安装
echo.
echo 分区说明:
echo   super.img        动态分区(system/product/vendor/odm/system_ext)
echo   boot.img         正常内核
echo   boot_root_apatch.img  带 APatch root 的 boot
echo   vendor_boot.img  厂商启动镜像（内含 recovery）
echo   dtbo.img         DTBO
echo   vbmeta.img       AVB 校验
echo   vbmeta_system.img  system 侧 AVB 校验
echo.

set MISSING=0
for %%f in (boot.img vendor_boot.img dtbo.img vbmeta.img vbmeta_system.img super.img) do (
    if not exist "%%f" (
        echo [错误] 缺少文件: %%f
        set MISSING=1
    )
)
if "!MISSING!"=="1" (
    echo.
    echo 请把所有分区镜像和本脚本放在同一文件夹内。
    pause
    exit /b 1
)

echo 正在检测设备，请稍候...
set FDEV=
for /f "tokens=1,2" %%a in ('fastboot devices 2^>^&1') do (
    if /i "%%b"=="fastboot" set FDEV=%%a
)
if "!FDEV!"=="" (
    echo.
    echo [错误] 未检测到 fastboot 设备。
    echo 请检查: 是否已进入 fastboot 模式、驱动是否安装、数据线是否正常。
    pause
    exit /b 1
)
set DEV=
for /f "tokens=2" %%a in ('fastboot getvar product 2^>^&1 ^| findstr /i "^product:"') do set DEV=%%a
if "!DEV!"=="" (
    echo.
    echo [错误] 无法读取设备型号。
    pause
    exit /b 1
)
echo 检测到设备: !DEV!
if /i "!DEV!"=="elish" goto DEV_OK
if /i "!DEV!"=="enuma" goto DEV_OK
echo.
echo [错误] 本刷机包仅支持 elish 或 enuma。
echo 当前设备为 !DEV!，为防止变砖已停止。
pause
exit /b 1
:DEV_OK

echo.
echo ------------------------------------------------------------
echo 是否清除数据 (wipe)？
echo   从 MIUI / HyperOS 刷入: 必须选 y
echo   从 17.0.181 或其他类原生系统刷入: 可先选 n，异常再清
echo ------------------------------------------------------------
:ASK_WIPE
set WIPE=n
set /p WIPE=请输入 y 清除数据 / n 保留数据（直接回车保留）:
if /i "!WIPE!"=="y" goto WIPE_OK
if /i "!WIPE!"=="n" goto WIPE_OK
if "!WIPE!"=="" (set WIPE=n & goto WIPE_OK)
echo 输入无效，请重新输入 y 或 n。
goto ASK_WIPE
:WIPE_OK

echo.
echo ------------------------------------------------------------
echo 是否擦除 FRP（恢复出厂保护）？
echo   y: 执行 fastboot erase frp（不删数据，仅清恢复出厂保护标记）
echo   n: 不擦除（一般不需要）
echo ------------------------------------------------------------
:ASK_FRP
set FRP=n
set /p FRP=请输入 y 擦除 / n 不擦（直接回车不擦）:
if /i "!FRP!"=="y" goto FRP_OK
if /i "!FRP!"=="n" goto FRP_OK
if "!FRP!"=="" (set FRP=n & goto FRP_OK)
echo 输入无效，请重新输入 y 或 n。
goto ASK_FRP
:FRP_OK

echo.
echo ------------------------------------------------------------
echo 是否需要 root (APatch)？
echo   y: 刷入 boot_root_apatch.img（开机后安装 APatch APK 管理 root）
echo   n: 刷入正常 boot.img（无 root）
echo ------------------------------------------------------------
:ASK_ROOT
set ROOT=n
set /p ROOT=请输入 y 需要 root / n 不需要（直接回车不 root）:
if /i "!ROOT!"=="y" goto ROOT_OK
if /i "!ROOT!"=="n" goto ROOT_OK
if "!ROOT!"=="" (set ROOT=n & goto ROOT_OK)
echo 输入无效，请重新输入 y 或 n。
goto ASK_ROOT
:ROOT_OK

if /i "!ROOT!"=="y" (
    if not exist "boot_root_apatch.img" (
        echo.
        echo [错误] 缺少 boot_root_apatch.img，无法刷入 root。
        echo 请重新运行脚本并选择 n，或把 boot_root_apatch.img 放进来。
        pause
        exit /b 1
    )
    set BOOTIMG=boot_root_apatch.img
) else (
    set BOOTIMG=boot.img
)

echo.
echo ============================================================
echo 开始刷入
echo   设备      : !DEV!
echo   boot 镜像 : !BOOTIMG!
echo   清除数据  : !WIPE!
echo   擦除 FRP  : !FRP!
echo ============================================================
echo.

echo [1/8] 设置当前槽位为 a ...
fastboot --set-active=a
if errorlevel 1 goto FAIL

if /i "!FRP!"=="y" (
    echo [2/8] 擦除 FRP ...
    fastboot erase frp
    if errorlevel 1 (
        echo [警告] 擦除 FRP 失败，继续刷机。
    )
) else (
    echo [2/8] 跳过 FRP 擦除
)

echo [3/8] 刷入 boot ...
fastboot flash boot !BOOTIMG!
if errorlevel 1 goto FAIL

echo [4/8] 刷入 vendor_boot（含 recovery）...
fastboot flash vendor_boot vendor_boot.img
if errorlevel 1 goto FAIL

echo [5/8] 刷入 dtbo / vbmeta ...
fastboot flash dtbo dtbo.img
if errorlevel 1 goto FAIL
fastboot flash vbmeta vbmeta.img
if errorlevel 1 goto FAIL
fastboot flash vbmeta_system vbmeta_system.img
if errorlevel 1 goto FAIL

echo [6/8] 进入 fastbootd ...
fastboot reboot fastboot
timeout /t 20 /nobreak >nul

echo [7/8] 刷入 super（约 4.9GB，请勿拔线）...
fastboot flash super super.img
if errorlevel 1 goto FAIL

if /i "!WIPE!"=="y" (
    echo [8/8] 清除数据 ...
    fastboot reboot bootloader
    timeout /t 15 /nobreak >nul
    fastboot -w
    if errorlevel 1 goto FAIL
) else (
    echo [8/8] 保留数据，跳过 wipe
)

echo.
echo 刷入完成，正在重启（首次开机 5-10 分钟）...
fastboot reboot

echo.
echo ============================================================
echo 全部完成。
echo ============================================================
pause
exit /b 0

:FAIL
echo.
echo [错误] 刷机中断，请检查上面的输出。
pause
exit /b 1