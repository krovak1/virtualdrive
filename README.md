# VirtualDrive

Virtuální mechanika pro Linux (obdoba VirtualCloneDrive) s přehledným tmavým GUI.
Připojí obraz disku jedním kliknutím nebo přetažením myší.

**Formáty:** ISO, IMG, UDF přímo; BIN/CUE, MDF, NRG se před připojením automaticky převedou.

## Funkce
- drag & drop i výběr souboru, více obrazů najednou
- seznam připojených obrazů s tlačítky Otevřít / Odpojit / Odpojit vše
- ikona v oznamovací oblasti, notifikace, jedna běžící instance
- dvojklik na ISO a položka „Připojit jako virtuální disk“ v Dolphinu
- bez hesla správce a bez kernelového modulu – připojuje přes `udisks2` (loop zařízení)

## Instalace
Hotové balíčky jsou na stránce [Releases](https://github.com/krovak1/virtualdrive/releases).

| Systém | Příkaz |
|---|---|
| Fedora | `sudo dnf install ./virtualdrive-*.noarch.rpm` |
| Debian / Ubuntu / Kubuntu | `sudo apt install ./virtualdrive_*_all.deb` |
| Arch / Manjaro | `makepkg -si` s přiloženým `PKGBUILD` |
| ze zdrojů | `sudo make install` (odinstalace `sudo make uninstall`) |

Pro převod BIN/CUE doinstaluj `bchunk`, pro MDF `mdf2iso`, pro NRG `nrg2iso`.

## Sestavení balíčků
```bash
./build.sh          # vše, co jde, do složky dist/
./build.sh deb      # jen DEB  (Fedora: sudo dnf install dpkg)
./build.sh rpm      # jen RPM  (Fedora: sudo dnf install rpm-build)
```

## Publikace na GitHub
```bash
./github.sh             # vytvoří repo, pushne, postaví balíčky a vydá Release
./github.sh --private   # totéž do soukromého repa
```
Nové vydání: změň číslo v souboru `VERSION` (a `VERSION` v `src/virtualdrive`) a znovu spusť `./github.sh`.

## Skripty
| Linux | Windows | Účel |
|---|---|---|
| `build.sh` | `build.bat` (přes WSL) | sestavení DEB/RPM/PKGBUILD do `dist/` |
| `github.sh` | `github.bat` | repo + push + tag + Release na GitHubu |

Pod Windows `github.bat` nahraje hotové balíčky ze složky `dist/` (jsou součástí zipu);
pokud tam nejsou, sestaví je přes WSL.

## Omezení
Disk se v systému tváří jako loop zařízení, ne jako fyzická optická mechanika.
Programy, které vyžadují „CD v mechanice“ (např. některé kopírovací ochrany), nemusí fungovat.

## Licence
GPL-3.0-or-later
