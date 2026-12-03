@echo off
rem Sestaveni balicku (DEB, RPM, PKGBUILD) pod Windows pres WSL.
rem Pouziti: build.bat [all^|deb^|rpm]
chcp 65001 >nul
cd /d "%~dp0"
where wsl >nul 2>&1
if errorlevel 1 (
  echo Pro sestaveni balicku je potreba WSL ^(wsl --install^), nebo pouzij build.sh na Linuxu.
  echo Hotove balicky jsou ve slozce dist\.
  exit /b 1
)
wsl bash ./build.sh %*
exit /b %errorlevel%
