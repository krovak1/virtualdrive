#!/usr/bin/env bash
# Sestaví balíčky VirtualDrive do složky dist/
#   ./build.sh          vše, co jde (tar.gz, deb, rpm, PKGBUILD)
#   ./build.sh deb      jen DEB      (dpkg-deb není nutný, umí to i Python)
#   ./build.sh rpm      jen RPM      (potřebuje rpmbuild;  na Fedoře: sudo dnf install rpm-build)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

VER="$(tr -d '[:space:]' < VERSION)"
WHAT="${1:-all}"
TOP="$PWD"
DIST="$TOP/dist"
BUILD="$TOP/build"
built=0

rm -rf "$DIST" "$BUILD"
mkdir -p "$DIST" "$BUILD"

# --- zdrojový archiv (základ pro RPM i Arch) ---------------------------------
tar --transform "s,^,virtualdrive-$VER/," -czf "$DIST/virtualdrive-$VER.tar.gz" \
    src data Makefile LICENSE README.md VERSION packaging
echo "OK  tar.gz"

# --- DEB ---------------------------------------------------------------------
build_deb() {
  local R="$BUILD/deb"
  mkdir -p "$R/DEBIAN" "$R/usr/share/doc/virtualdrive"
  make -s install DESTDIR="$R" PREFIX=/usr
  install -Dm644 LICENSE "$R/usr/share/doc/virtualdrive/copyright"
  local size; size=$(du -sk "$R/usr" | cut -f1)
  sed -e "s/@VERSION@/$VER/" -e "s/@SIZE@/$size/" packaging/debian/control > "$R/DEBIAN/control"
  install -m755 packaging/debian/postinst packaging/debian/postrm "$R/DEBIAN/"
  (cd "$R" && find usr -type f -exec md5sum {} + > DEBIAN/md5sums)
  find "$R" -type d -exec chmod 755 {} +
  local out="$DIST/virtualdrive_${VER}_all.deb"
  if command -v dpkg-deb >/dev/null && [ -z "${FORCE_PY_DEB:-}" ]; then
    dpkg-deb --root-owner-group --build "$R" "$out" >/dev/null
  else
    # bez dpkg-deb (např. Fedora): vlastní sestavení v Pythonu
    python3 packaging/debian/mkdeb.py "$R" "$out"
  fi
  echo "OK  deb"; built=1
}

# --- RPM ---------------------------------------------------------------------
build_rpm() {
  if ! command -v rpmbuild >/dev/null; then
    echo "!!  RPM přeskočen: chybí rpmbuild (Fedora: sudo dnf install rpm-build)"; return 0
  fi
  local T="$BUILD/rpm"
  mkdir -p "$T"/{SOURCES,SPECS,BUILD,RPMS,SRPMS,BUILDROOT}
  cp "$DIST/virtualdrive-$VER.tar.gz" "$T/SOURCES/"
  sed -e "s/@VERSION@/$VER/g" -e "s/@DATE@/$(LC_ALL=C date +'%a %b %d %Y')/" \
      packaging/rpm/virtualdrive.spec.in > "$T/SPECS/virtualdrive.spec"
  # mimo RPM distribuce (Debian/Ubuntu) rpm nezná BuildRequires -> --nodeps
  local nodeps=""; command -v dnf >/dev/null || command -v zypper >/dev/null || nodeps="--nodeps"
  rpmbuild -bb --quiet $nodeps --define "_topdir $T" --define "dist %{nil}" "$T/SPECS/virtualdrive.spec"
  cp "$T"/RPMS/noarch/*.rpm "$DIST/"
  echo "OK  rpm"; built=1
}

case "$WHAT" in
  deb) build_deb ;;
  rpm) build_rpm ;;
  all) build_deb; build_rpm ;;
  *)   echo "Použití: $0 [all|deb|rpm]"; exit 2 ;;
esac

# --- PKGBUILD pro Arch/Manjaro -------------------------------------------------
sed "s/@VERSION@/$VER/" packaging/arch/PKGBUILD.in > "$DIST/PKGBUILD"
echo "OK  PKGBUILD"

(cd "$DIST" && sha256sum * > SHA256SUMS.txt)
[ "$built" = 1 ] || { echo "Žádný balíček nevznikl."; exit 1; }
echo; ls -lh "$DIST"
