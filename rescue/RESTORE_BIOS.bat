@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
title ВОССТАНОВЛЕНИЕ BIOS из бекапа
for %%I in ("%~dp0..") do set "ROOT=%%~fI"
cd /d "%ROOT%"

echo ==============================================================
echo   ВОССТАНОВЛЕНИЕ BIOS ИЗ БЕКАПА  -  ОСТОРОЖНО!
echo ==============================================================
echo Без параметров: автоматически берётся САМЫЙ СВЕЖИЙ бекап
echo из папки BACKUPS (то, что снял MAKE_BACKUP.bat).
echo Можно перетащить конкретный файл дампа на иконку скрипта.
echo.

rem ---------- выбор файла дампа ----------
set "FILE="
if not "%~1"=="" set "FILE=%~f1"
if not defined FILE (
  for /f "delims=" %%F in ('dir /b /a-d /o-d "BACKUPS\BIOS_*.bin" 2^>nul') do (
    if not defined FILE set "FILE=%ROOT%\BACKUPS\%%F"
  )
)
if not defined FILE (
  echo В папке BACKUPS нет бекапов и файл не указан.
  echo Сначала снимите бекап (один раз):  MAKE_BACKUP.bat
  echo или перетащите файл дампа прямо на иконку этого скрипта.
  pause
  exit /b 1
)

if not exist "%FILE%" (
  echo Файл не найден: "%FILE%"
  pause
  exit /b 1
)

for %%A in ("%FILE%") do set "SZ=%%~zA"
set "MODE="
if "!SZ!"=="16777216" set "MODE=full"
if "!SZ!"=="10489856" set "MODE=region"
if not defined MODE (
  echo Неожиданный размер файла: !SZ! байт.
  echo Ожидался 16777216 ^(полный^) или 10489856 ^(BIOS-регион^). Отмена.
  pause
  exit /b 1
)

rem ---------- права администратора ----------
net session >nul 2>&1
if errorlevel 1 (
  echo Требуются права администратора - запрашиваю UAC...
  if "%~1"=="" (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  ) else (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%~1' -Verb RunAs"
  )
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
  pause
  exit /b 1
)
if "!MODE!"=="region" if "!TOOLNAME!"=="AFUWIN" (
  echo AFUWIN требует ПОЛНЫЙ 16МБ образ ^(BIOS-регион 10.5МБ умеет только FPT^).
  pause
  exit /b 1
)

for /f %%h in ('powershell -NoProfile -Command "(Get-FileHash -LiteralPath '%FILE%' -Algorithm SHA256).Hash"') do set "HASH=%%h"
echo Файл:    %FILE%
echo Размер:  !SZ! байт  ^(режим: !MODE!^)
echo SHA-256: !HASH!
echo Сверьте хэш с BACKUPS\backup_log.txt, если бекап под подозрением.
echo.
echo ПОДКЛЮЧИТЕ ЗАРЯДКУ. НЕ выключайте ноутбук и не закрывайте окно
echo во время прошивки - это может окирпичить машину!
echo.
set /p CONF=Введите YES и Enter, чтобы начать прошивку: 
if /i not "!CONF!"=="YES" (
  echo Отменено.
  pause
  exit /b 1
)

if "!TOOLNAME!"=="AFUWIN" (
  echo Прошиваю ^(AFUWIN: главный блок + boot block + NVRAM, настройки сохраняются^)...
  "!TOOL!" "%FILE%" /P /N /B /SP
)
if "!TOOLNAME!"=="FPT" (
  if "!MODE!"=="full" (
    echo Прошиваю ^(FPT: все доступные регионы^)...
    "!TOOL!" -f "%FILE%"
  )
  if "!MODE!"=="region" (
    echo Прошиваю ^(FPT: только BIOS-регион^)...
    "!TOOL!" -BIOS -f "%FILE%"
  )
)

echo.
echo Процесс прошивки завершён. Перезагрузите ноутбук,
echo затем в BIOS: Load Optimized Defaults ^(F4^) и Save ^(F10^).
pause
