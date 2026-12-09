@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title БЕКАП BIOS - один раз и навсегда
cd /d "%~dp0"

echo ==============================================================
echo   БЕКАП ТЕКУЩЕГО BIOS - ЗАПУСКАЕТСЯ ОДИН РАЗ
echo   Ничего не прошивает, никаких задач и автозапусков
echo   не создаёт. Сняли дамп - и всё, он у вас навсегда.
echo ==============================================================
echo.
net session >nul 2>&1
if errorlevel 1 (
  echo Требуются права администратора - запрашиваю UAC...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b 0
)

rem ---------- ищем инструмент ----------
set "TOOL="
set "TOOLNAME="
if exist "Tools\AFUWINx64\AFUWINx64.EXE" set "TOOL=Tools\AFUWINx64\AFUWINx64.EXE"&& set "TOOLNAME=AFUWIN"
if not defined TOOL for %%p in (AFUWINx64.EXE) do set "TOOL=%%~$PATH:p"&& if defined TOOL set "TOOLNAME=AFUWIN"
if not defined TOOL (
  if exist "Tools\FPTW64\FPTW64.exe" set "TOOL=Tools\FPTW64\FPTW64.exe"&& set "TOOLNAME=FPT"
)
if not defined TOOL (
  for %%p in (FPTW64.exe) do set "TOOL=%%~$PATH:p"&& if defined TOOL set "TOOLNAME=FPT"
)
if not defined TOOL (
  echo Не найден ни Tools\AFUWINx64\AFUWINx64.EXE, ни Tools\FPTW64\FPTW64.exe.
  echo Распакован ли пакет полностью? Папка Tools должна лежать рядом со скриптом.
  goto end
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm"') do set "STAMP=%%i"
set "OUTDIR=%~dp0BACKUPS"
mkdir "%OUTDIR%" >nul 2>&1
echo Инструмент: !TOOL!
echo Сохраняю в: %OUTDIR%
echo.

set "OUTFILE=%OUTDIR%\BIOS_full_%STAMP%.bin"
if "!TOOLNAME!"=="AFUWIN" (
  echo Считываю текущий BIOS ^(AFUWIN, команда /O - только чтение^)...
  "!TOOL!" "%OUTFILE%" /O
)
if "!TOOLNAME!"=="FPT" (
  echo Считываю текущий BIOS ^(FPT, команда -D = Dump SPI^)...
  "!TOOL!" -D "%OUTFILE%"
  if errorlevel 1 (
    echo.
    echo Полный дамп не удался ^(регионы заблокированы ME^) - пробую только BIOS-регион...
    set "OUTFILE=%OUTDIR%\BIOS_region_%STAMP%.bin"
    "!TOOL!" -BIOS -D "%OUTFILE%"
  )
)
echo.

if not exist "%OUTFILE%" (
  echo ДАМП НЕ СОЗДАН. Причины: нет прав администратора,
  echo включена Изоляция ядра ^(HVCI^) - временно выключите её
  echo ^(Безопасность Windows -^> Безопасность устройства -^> Изоляция ядра^),
  echo либо утилита не подошла к платформе. Подробности в README.
  goto end
)

for %%A in ("%OUTFILE%") do set "SZ=%%~zA"
echo --------------------------------------------------------------
echo Файл дампа: %OUTFILE%
echo Размер: !SZ! байт  ^(полный = 16777216, BIOS-регион = 10489856^)
for /f %%h in ('powershell -NoProfile -Command "(Get-FileHash -LiteralPath '!OUTFILE!' -Algorithm SHA256).Hash"') do set "HASH=%%h"
echo SHA-256: !HASH!
echo --------------------------------------------------------------
echo.
echo ГОТОВО - ЭТО ВАШ ЭТАЛОННЫЙ ДАМП, БЕКАП СДЕЛАН НАВСЕГДА:
echo  1) Скопируйте BACKUPS\ на отдельную флешку и в облако.
echo  2) Восстановление в будущем: rescue\RESTORE_BIOS.bat
echo     (сам возьмёт этот дамп) или перетащить файл на его иконку.
echo  3) Повторять не нужно: настройки BIOS меняются поверх,
echo     сам чип с этим дампом не сравнивается.
echo.
echo ВНИМАНИЕ: файл дампа содержит серийный номер, UUID и MAC вашей
echo машины - НЕ публикуйте его и не отправляйте посторонним.
:end
pause
