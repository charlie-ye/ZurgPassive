@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title ZurgPassive v3.1.0 安装程序

echo ==========================================================
echo    ZurgPassive v3.1.0  Stray 菌克无害化模组
echo    完整包：将安装 UE4SS 4.0.0-39 + 本模组
echo ==========================================================
echo.
echo  重要提醒：Steam 零售版主程序被 SteamStub 加密，
echo  UE4SS 无法扫描其特征码。本安装程序【不会】改动你的
echo  主程序，你需要自备脱壳的 Stray-Win64-Shipping.exe。
echo.
echo ----------------------------------------------------------
echo.

set "PKGROOT=%~dp0"
set "TARGET="

rem ===== 1) 从 Steam 卸载注册表项定位（AppID 1332010）=====
for %%K in (
  "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1332010"
  "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1332010"
  "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1332010"
) do (
  if not defined TARGET (
    for /f "tokens=2,*" %%A in ('reg query %%K /v InstallLocation 2^>nul ^| findstr /i "InstallLocation"') do (
      if exist "%%~B\Hk_project\Binaries\Win64" set "TARGET=%%~B\Hk_project\Binaries\Win64"
    )
  )
)

rem ===== 2) 固定候选路径 =====
if not defined TARGET (
  for %%P in (
    "C:\Program Files (x86)\Steam\steamapps\common\Stray"
    "D:\SteamLibrary\steamapps\common\Stray"
    "E:\SteamLibrary\steamapps\common\Stray"
    "F:\SteamLibrary\steamapps\common\Stray"
    "D:\Steam\steamapps\common\Stray"
  ) do (
    if not defined TARGET if exist "%%~P\Hk_project\Binaries\Win64" set "TARGET=%%~P\Hk_project\Binaries\Win64"
  )
)

rem ===== 3) 手动输入 =====
if not defined TARGET (
  echo 未自动找到 Stray 安装目录。
  echo 请把 Stray 的安装根目录（含 Hk_project 的那一层）拖到这里再回车：
  set /p "MANUAL=  路径: "
  if exist "!MANUAL!\Hk_project\Binaries\Win64" (
    set "TARGET=!MANUAL!\Hk_project\Binaries\Win64"
  ) else if exist "!MANUAL!" (
    set "TARGET=!MANUAL!"
  )
)

if not defined TARGET (
  echo.
  echo [失败] 没有定位到 Hk_project\Binaries\Win64 目录，安装已取消。
  pause
  exit /b 1
)

echo 目标目录: %TARGET%
echo.

rem ===== 备份已存在的 UE4SS =====
if exist "%TARGET%\ue4ss" (
  set "BKNAME=ue4ss_bak_!RANDOM!"
  if exist "%TARGET%\!BKNAME!" set "BKNAME=ue4ss_bak_!RANDOM!!RANDOM!"
  echo 检测到已有 ue4ss 目录，备份为 !BKNAME!
  move "%TARGET%\ue4ss" "%TARGET%\!BKNAME!" >nul
  if errorlevel 1 (
    echo [错误] 无法重命名已有 ue4ss 目录，可能有程序正在占用。
    pause
    exit /b 1
  )
)

rem ===== 复制 UE4SS =====
echo [1/3] 安装 UE4SS 核心 ...
copy /y "%PKGROOT%dwmapi.dll" "%TARGET%\dwmapi.dll" >nul
if errorlevel 1 goto FAIL
xcopy "%PKGROOT%ue4ss" "%TARGET%\ue4ss\" /E /I /Y /Q >nul
if errorlevel 1 goto FAIL

rem ===== 备份原主程序（仅首次）=====
echo [2/3] 备份原始主程序 ...
if not exist "%TARGET%\Stray-Win64-Shipping.exe.zurgpassive_backup" (
  copy /y "%TARGET%\Stray-Win64-Shipping.exe" "%TARGET%\Stray-Win64-Shipping.exe.zurgpassive_backup" >nul
  echo       已备份为 Stray-Win64-Shipping.exe.zurgpassive_backup
) else (
  echo       备份已存在，跳过
)

rem ===== 校验模组 =====
echo [3/3] 校验模组文件 ...
if not exist "%TARGET%\ue4ss\Mods\ZurgPassive\scripts\main.lua" goto FAIL

echo.
echo ==========================================================
echo   安装完成
echo ==========================================================
echo   模组位置: %TARGET%\ue4ss\Mods\ZurgPassive
echo   配置文件: %TARGET%\ue4ss\UE4SS-settings.ini（已锁定引擎 4.27）
echo.
echo   启动游戏后，在 %TARGET%\ue4ss\UE4SS.log 中应能看到：
echo     [ZurgPassive]  ZurgPassive v3.1.0 loaded
echo.
echo   游戏内按键：F7 开关模组    F9 冻结菌克移动
echo ==========================================================
goto END

:FAIL
echo.
echo [错误] 复制失败。请检查权限，或游戏是否仍在运行。
echo 建议先完全退出 Steam 与游戏后再运行本程序。

:END
echo.
pause
endlocal
