@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title ZurgPassive 卸载程序

echo ==========================================================
echo    ZurgPassive 卸载程序
echo ==========================================================
echo.

set "TARGET="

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

if not defined TARGET (
  for %%P in (
    "C:\Program Files (x86)\Steam\steamapps\common\Stray"
    "D:\SteamLibrary\steamapps\common\Stray"
    "E:\SteamLibrary\steamapps\common\Stray"
    "F:\SteamLibrary\steamapps\common\Stray"
  ) do (
    if not defined TARGET if exist "%%~P\Hk_project\Binaries\Win64" set "TARGET=%%~P\Hk_project\Binaries\Win64"
  )
)

if not defined TARGET (
  echo 未自动找到 Stray 目录，请拖入安装根目录再回车：
  set /p "MANUAL=  路径: "
  if exist "!MANUAL!\Hk_project\Binaries\Win64" set "TARGET=!MANUAL!\Hk_project\Binaries\Win64"
)

if not defined TARGET (
  echo [失败] 未定位到游戏目录。
  pause
  exit /b 1
)

echo 目标目录: %TARGET%
echo.
echo 将要删除：
echo   %TARGET%\ue4ss\
echo   %TARGET%\dwmapi.dll
echo.
set /p "OK=确认？(Y/N) "
if /i not "%OK%"=="Y" (
  echo 已取消。
  pause
  exit /b 0
)

if exist "%TARGET%\ue4ss" (
  rmdir /s /q "%TARGET%\ue4ss"
  echo 已删除 ue4ss\
)
if exist "%TARGET%\dwmapi.dll" (
  del /f /q "%TARGET%\dwmapi.dll"
  echo 已删除 dwmapi.dll
)

echo.
echo ==========================================================
echo   卸载完成
echo ==========================================================
if exist "%TARGET%\Stray-Win64-Shipping.exe.zurgpassive_backup" (
  echo  检测到原版主程序备份：
  echo    Stray-Win64-Shipping.exe.zurgpassive_backup
  echo  如需回到完全干净状态，请先删除当前 exe，
  echo  再把上面这个文件改名为 Stray-Win64-Shipping.exe
)
echo.
pause
endlocal
