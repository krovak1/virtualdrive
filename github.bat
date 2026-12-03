@echo off
setlocal EnableDelayedExpansion
rem Jednim spustenim: git init, commit, vytvoreni repozitare na GitHubu, push,
rem tag a GitHub Release s balicky ze slozky dist\.
rem Potrebuje git a gh (GitHub CLI), napr.:  winget install Git.Git GitHub.cli
rem Pouziti: github.bat            verejne repo
rem          github.bat --private  soukrome repo
chcp 65001 >nul
cd /d "%~dp0"

set OWNER=krovak1
set REPO=virtualdrive
set DESC=Virtualni mechanika pro Linux - pripojeni ISO/IMG/BIN-CUE/MDF/NRG obrazu s prehlednym GUI
set VIS=--public
if /i "%~1"=="--private" set VIS=--private
set /p VER=<VERSION
set TAG=v%VER%

where git >nul 2>&1 || (echo Chybi git & exit /b 1)
where gh >nul 2>&1 || (echo Chybi gh - GitHub CLI & exit /b 1)

gh auth status >nul 2>&1 || gh auth login -h github.com -p https -w
if errorlevel 1 exit /b 1
gh auth setup-git >nul 2>&1

git config user.name >nul 2>&1 || git config user.name %OWNER%
git config user.email >nul 2>&1 || git config user.email %OWNER%@users.noreply.github.com

if not exist .git git init -q -b main
git add -A
git diff --cached --quiet || git commit -q -m "VirtualDrive %VER%"
git branch -M main

gh repo view %OWNER%/%REPO% >nul 2>&1
if errorlevel 1 (
  gh repo create %OWNER%/%REPO% %VIS% --description "%DESC%" --source=. --remote=origin
  if errorlevel 1 exit /b 1
)
git remote get-url origin >nul 2>&1 || git remote add origin https://github.com/%OWNER%/%REPO%.git
git fetch -q origin main >nul 2>&1
if not errorlevel 1 (
  git merge-base --is-ancestor origin/main HEAD >nul 2>&1
  if errorlevel 1 (
    git reset -q --soft origin/main
    git add -A
    git diff --cached --quiet || git commit -q -m "VirtualDrive %VER%"
  )
)
git push -u origin main
if errorlevel 1 exit /b 1
gh repo edit %OWNER%/%REPO% --add-topic linux --add-topic iso --add-topic pyqt6 --add-topic disk-image --add-topic virtual-drive >nul 2>&1

rem balicky: pouzij hotove ve slozce dist\, jinak zkus sestavit pres WSL
if not exist dist\*.rpm (
  where wsl >nul 2>&1
  if errorlevel 1 (
    echo Slozka dist\ je prazdna a WSL neni k dispozici - balicky nelze sestavit.
    exit /b 1
  )
  wsl bash ./build.sh
  if errorlevel 1 exit /b 1
)

git tag -f -a %TAG% -m "VirtualDrive %VER%" >nul
git push -f origin %TAG%

set FILES=
for %%f in (dist\*) do set FILES=!FILES! "%%f"

gh release view %TAG% >nul 2>&1
if errorlevel 1 (
  gh release create %TAG% !FILES! --title "VirtualDrive %VER%" --notes "VirtualDrive %VER% - Fedora: dnf install ./virtualdrive-%VER%-1.noarch.rpm - Debian/Ubuntu: apt install ./virtualdrive_%VER%_all.deb - Arch: makepkg -si s PKGBUILD"
) else (
  gh release upload %TAG% !FILES! --clobber
)
if errorlevel 1 exit /b 1

echo.
echo Hotovo: https://github.com/%OWNER%/%REPO%/releases/tag/%TAG%
