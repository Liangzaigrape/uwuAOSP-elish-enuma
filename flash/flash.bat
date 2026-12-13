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
echo   2. 设备已进入 fastboot 模式（关机后按住 音量下 + 电源，出现 FASTBOOT 字样）
echo   3. 数据线连接正常，驱动已安装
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

rem ---------- 查找 fastboot ----------
set "FB="
if exist "%~dp0fastboot.exe" set "FB=%~dp0fastboot.exe"
if not defined FB if exist "%~dp0platform-tools\fastboot.exe" set "FB=%~dp0platform-tools\fastboot.exe"
if not defined FB for /f "delims=" %%i in ('where fastboot 2^>nul') do if not defined FB set "FB=%%i"

if not defined FB (
    echo.
    echo [错误] 找不到 fastboot.exe
    echo.
    echo 你的电脑没有安装 Android platform-tools，或者没加到 PATH。
    echo 请任选一种方式解决：
    echo   1. 下载 platform-tools 并解压，把里面的 fastboot.exe 放到本脚本同一文件夹
    echo   2. 把 platform-tools 文件夹加入系统环境变量 PATH，然后重开本脚本
    echo.
    echo 下载地址:
    echo   https://developer.android.com/studio/releases/platform-tools
    echo   https://dl.google.com/android/repository/platform-tools-latest-windows.zip
    echo.
    pause
    exit /b 1
)
echo 使用 fastboot: "!FB!"
echo.

rem ---------- 等待设备 ----------
echo 正在等待 fastboot 设备（最多 60 秒）...
set "FDEV="
set "TRY=0"
:WAIT_DEV
set /a TRY+=1
"%FB%" devices > "%TEMP%\uwu_fb_devices.txt" 2>&1
set "FDEV="
for /f "tokens=1,2" %%a in ('type "%TEMP%\uwu_fb_devices.txt"') do (
    if /i "%%b"=="fastboot" set "FDEV=%%a"
)
if defined FDEV goto DEV_FOUND
if !TRY! GEQ 30 goto DEV_TIMEOUT
<nul set /p "=."
ping -n 3 127.0.0.1 >nul
goto WAIT_DEV

:DEV_TIMEOUT
echo.
echo.
echo [错误] 60 秒内没有检测到 fastboot 设备。
echo.
echo fastboot devices 的输出是:
type "%TEMP%\uwu_fb_devices.txt"
echo.
rem 检查是不是还在系统模式（adb）
set "ADB="
if exist "%~dp0adb.exe" set "ADB=%~dp0adb.exe"
if not defined ADB if exist "%~dp0platform-tools\adb.exe" set "ADB=%~dp0platform-tools\adb.exe"
if not defined ADB for /f "delims=" %%i in ('where adb 2^>nul') do if not defined ADB set "ADB=%%i"
if defined ADB (
    "%ADB%" devices > "%TEMP%\uwu_adb_devices.txt" 2>&1
    findstr /i "device$" "%TEMP%\uwu_adb_devices.txt" >nul 2>&1
    if not errorlevel 1 (
        echo [提示] 检测到设备还在系统模式（adb），不是 fastboot 模式。
        echo        请执行: adb reboot bootloader
        echo        或者关机后按住 音量下 + 电源 进入 fastboot。
        echo.
    )
)
echo 请依次检查:
echo   1. 平板是否真的在 fastboot 模式（屏幕显示 FASTBOOT / fastboot 字样）
echo   2. 换一根支持数据传输的 USB 线，换电脑后面的 USB 口
echo   3. 打开设备管理器，看有没有黄色感叹号或 "Android Bootloader Interface"
echo      没有的话安装小米 USB 驱动 / Google USB Driver
echo   4. 如果电脑装了手机助手、豌豆荚等，先退出，可能抢占设备
echo.
pause
exit /b 1

:DEV_FOUND
echo.
echo 检测到设备: !FDEV!
echo.

set "DEV="
"%FB%" getvar product > "%TEMP%\uwu_fb_product.txt" 2>&1
for /f "tokens=2" %%a in ('type "%TEMP%\uwu_fb_product.txt" ^| findstr /i "^product:"') do set "DEV=%%a"
if "!DEV!"=="" (
    echo [错误] 能连上 fastboot，但读取机型失败。
    echo 下面是 getvar product 的输出:
    type "%TEMP%\uwu_fb_product.txt"
    pause
    exit /b 1
)
echo 设备型号: !DEV!
if /i not "!DEV!"=="elish" if /i not "!DEV!"=="enuma" (
    echo.
    echo [错误] 本刷机包仅支持 elish / enuma，当前设备为 !DEV!。
    pause
    exit /b 1
)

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
"%FB%" --set-active=a
if errorlevel 1 goto FAIL

if /i "!FRP!"=="y" (
    echo [2/8] 擦除 FRP ...
    "%FB%" erase frp
    if errorlevel 1 (
        echo [警告] 擦除 FRP 失败，继续刷机。
    )
) else (
    echo [2/8] 跳过 FRP 擦除
)

echo [3/8] 刷入 boot ...
"%FB%" flash boot !BOOTIMG!
if errorlevel 1 goto FAIL

echo [4/8] 刷入 vendor_boot（含 recovery）...
"%FB%" flash vendor_boot vendor_boot.img
if errorlevel 1 goto FAIL

echo [5/8] 刷入 dtbo / vbmeta ...
"%FB%" flash dtbo dtbo.img
if errorlevel 1 goto FAIL
"%FB%" flash vbmeta vbmeta.img
if errorlevel 1 goto FAIL
"%FB%" flash vbmeta_system vbmeta_system.img
if errorlevel 1 goto FAIL

echo [6/8] 进入 fastbootd ...
"%FB%" reboot fastboot
timeout /t 20 /nobreak >nul

echo [7/8] 刷入 super（约 4.9GB，请勿拔线）...
"%FB%" flash super super.img
if errorlevel 1 goto FAIL

if /i "!WIPE!"=="y" (
    echo [8/8] 清除数据 ...
    "%FB%" reboot bootloader
    timeout /t 15 /nobreak >nul
    "%FB%" -w
    if errorlevel 1 goto FAIL
) else (
    echo [8/8] 保留数据，跳过 wipe
)

echo.
echo 刷入完成，正在重启（首次开机 5-10 分钟）...
"%FB%" reboot

echo.
echo ============================================================
echo 全部完成。若卡在开机动画，可进 recovery 做一次 Factory reset。
echo ============================================================
pause
exit /b 0

:FAIL
echo.
echo [错误] 刷机中断，请检查上面的输出。
pause
exit /b 1
