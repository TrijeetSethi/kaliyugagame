@echo off
setlocal enabledelayedexpansion
REM ============================================================
REM  KALI YUGA - SELL SHEET BUILDER  (Windows, no installs)
REM  Rebuilds the PDF + PNG from Kali-Yuga-Sell-Sheet.html after
REM  you swap art in \assets or edit the HTML.
REM  Uses Microsoft Edge (or Chrome) - already on your PC.
REM  HOW TO USE: just double-click this file.
REM ============================================================

REM --- Always run from this script's own folder ---
cd /d "%~dp0"
set "HTML=%~dp0Kali-Yuga-Sell-Sheet.html"
set "PDF=%~dp0Kali-Yuga-Sell-Sheet.pdf"
set "PNG=%~dp0Kali-Yuga-Sell-Sheet.png"
set "PROFILE=%TEMP%\kaliyuga_render"

if not exist "%HTML%" (
  echo [X] Cannot find "%HTML%".
  echo     Keep build.bat in the same folder as the HTML file.
  pause & exit /b 1
)

REM --- Locate a Chromium-based browser ---
set "BROWSER="
for %%P in (
  "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
  "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
  "C:\Program Files\Google\Chrome\Application\chrome.exe"
  "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
  "%LocalAppData%\Google\Chrome\Application\chrome.exe"
) do if not defined BROWSER if exist %%~P set "BROWSER=%%~P"

if not defined BROWSER for %%B in (msedge.exe chrome.exe) do if not defined BROWSER (
  for /f "delims=" %%W in ('where %%B 2^>nul') do if not defined BROWSER set "BROWSER=%%W"
)

if not defined BROWSER (
  echo [X] Could not find Microsoft Edge or Google Chrome.
  echo     Install either one, then run this again.
  pause & exit /b 1
)
echo Using browser: "!BROWSER!"
echo.

set "COMMON=--headless --disable-gpu --no-first-run --no-default-browser-check --disable-background-networking --disable-sync --disable-extensions --disable-component-update --user-data-dir=!PROFILE! --virtual-time-budget=5000"

echo [1/2] Building print-ready PDF (US Letter 8.5 x 11) ...
"!BROWSER!" %COMMON% --no-pdf-header-footer --print-to-pdf="%PDF%" "%HTML%"

echo [2/2] Building high-res PNG (300 DPI, 2550 x 3300) ...
"!BROWSER!" %COMMON% --hide-scrollbars --force-device-scale-factor=3.125 --window-size=816,1056 --screenshot="%PNG%" "%HTML%"

echo.
if exist "%PDF%" (echo   [OK]   %PDF%) else (echo   [FAIL] PDF was not created)
if exist "%PNG%" (echo   [OK]   %PNG%) else (echo   [FAIL] PNG was not created)
echo.
echo Done. You can close this window.
pause
