@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title ZurgPassive v3.1.0 安装程序（轻量包）

echo ==========================================================
echo    ZurgPassive v3.1.0  Stray 菌克无害化模组
echo    轻量包：假设你已经装好 UE4SS 4.0.0-39
echo ==========================================================
echo.

set "PKGROOT=%~dp0"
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

if not exist "%TARGET%\ue4ss" (
  echo.
  echo [失败] 该目录下没有 ue4ss，说明 UE4SS 还没装。
  echo 请先装 UE4SS 4.0.0-39（experimental），或者改用「完整包」。
  pause
  exit /b 1
)

echo [1/2] 复制模组 ...
if exist "%TARGET%\ue4ss\Mods\ZurgPassive" rmdir /s /q "%TARGET%\ue4ss\Mods\ZurgPassive"
xcopy "%PKGROOT%ZurgPassive" "%TARGET%\ue4ss\Mods\ZurgPassive\" /E /I /Y /Q >nul
if errorlevel 1 (
  echo [错误] 复制失败，请确认游戏已完全退出。
  pause
  exit /b 1
)

echo [2/2] 写入 mods.txt ...
if exist "%TARGET%\ue4ss\Mods\mods.txt" (
  findstr /i /c:"ZurgPassive" "%TARGET%\ue4ss\Mods\mods.txt" >nul
  if errorlevel 1 (
    copy /y "%TARGET%\ue4ss\Mods\mods.txt" "%TARGET%\ue4ss\Mods\mods.txt.bak" >nul
    echo.>> "%TARGET%\ue4ss\Mods\mods.txt"
    echo ZurgPassive : 1>> "%TARGET%\ue4ss\Mods\mods.txt"
    echo      已追加加载项（原文件备份为 mods.txt.bak）
  ) else (
    echo      已存在加载项，跳过
  )
) else (
  copy /y "%PKGROOT%mods.txt" "%TARGET%\ue4ss\Mods\mods.txt" >nul
  echo      已写入 mods.txt
)

echo.
echo ==========================================================
echo   安装完成
echo   模组位置: %TARGET%\ue4ss\Mods\ZurgPassive
echo   验证方式: 看 %TARGET%\ue4ss\UE4SS.log 里有没有
echo             [ZurgPassive]  ZurgPassive v3.1.0 loaded
echo   游戏内按键: F7 开关    F9 冻结菌克
echo ==========================================================
echo.
pause
endlocal
