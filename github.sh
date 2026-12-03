#!/usr/bin/env bash
# Jedním spuštěním: git init -> commit -> vytvoření repozitáře na GitHubu -> push
# -> build balíčků -> tag -> GitHub Release s DEB/RPM/PKGBUILD.
# Potřebuje: git a gh (Fedora: sudo dnf install git gh).  Opakované spuštění je bezpečné.
#   ./github.sh              veřejné repo
#   ./github.sh --private    soukromé repo
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

OWNER="krovak1"
REPO="virtualdrive"
DESC="Virtuální mechanika pro Linux – připojení ISO/IMG/BIN-CUE/MDF/NRG obrazů s přehledným GUI"
VIS="--public"; [ "${1:-}" = "--private" ] && VIS="--private"
VER="$(tr -d '[:space:]' < VERSION)"
TAG="v$VER"

for c in git gh; do
  command -v "$c" >/dev/null || { echo "Chybí $c (sudo dnf install $c)"; exit 1; }
done

# přihlášení k GitHubu (otevře prohlížeč, jen když ještě nejsi přihlášený)
gh auth status >/dev/null 2>&1 || gh auth login -h github.com -p https -w
gh auth setup-git >/dev/null 2>&1 || true

# git identita, pokud není nastavená
git config user.name  >/dev/null || git config user.name  "$OWNER"
git config user.email >/dev/null || git config user.email "$OWNER@users.noreply.github.com"

# lokální repozitář + commit
[ -d .git ] || git init -q -b main
git add -A
git diff --cached --quiet || git commit -q -m "VirtualDrive $VER"
git branch -M main

# repozitář na GitHubu
if ! gh repo view "$OWNER/$REPO" >/dev/null 2>&1; then
  gh repo create "$OWNER/$REPO" $VIS --description "$DESC" --source=. --remote=origin
fi
git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$OWNER/$REPO.git"
# když na GitHubu už je historie, kterou lokálně nemáme (např. po novém rozbalení zipu
# bez složky .git), naváž na ni a nepřepisuj ji
if git fetch -q origin main 2>/dev/null && ! git merge-base --is-ancestor origin/main HEAD 2>/dev/null; then
  git reset -q --soft origin/main
  git add -A
  git diff --cached --quiet || git commit -q -m "VirtualDrive $VER"
fi
git push -u origin main
gh repo edit "$OWNER/$REPO" --add-topic linux --add-topic iso --add-topic pyqt6 \
   --add-topic disk-image --add-topic virtual-drive >/dev/null 2>&1 || true

# balíčky
./build.sh

# tag + release
# tag vždy ukazuje na aktuální commit (při opakovaném spuštění se přesune)
git tag -f -a "$TAG" -m "VirtualDrive $VER" >/dev/null
git push -f origin "$TAG"
NOTES="VirtualDrive $VER

- Fedora / openSUSE: \`sudo dnf install ./virtualdrive-$VER-1.noarch.rpm\`
- Debian / Ubuntu / Kubuntu: \`sudo apt install ./virtualdrive_${VER}_all.deb\`
- Arch / Manjaro: \`makepkg -si\` s přiloženým PKGBUILD"
if gh release view "$TAG" >/dev/null 2>&1; then
  gh release upload "$TAG" dist/* --clobber
else
  gh release create "$TAG" dist/* --title "VirtualDrive $VER" --notes "$NOTES"
fi

echo
echo "Hotovo: https://github.com/$OWNER/$REPO/releases/tag/$TAG"
