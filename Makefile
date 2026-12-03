# VirtualDrive - instalace: sudo make install   (DESTDIR a PREFIX lze zmenit)
.RECIPEPREFIX = >
PREFIX ?= /usr
DESTDIR ?=
SIZES = 16 22 24 32 48 64 96 128 256 512
SHARE = $(DESTDIR)$(PREFIX)/share

install:
> install -Dm755 src/virtualdrive $(DESTDIR)$(PREFIX)/bin/virtualdrive
> install -Dm644 data/virtualdrive.desktop $(SHARE)/applications/virtualdrive.desktop
> install -Dm644 data/virtualdrive-servicemenu.desktop $(SHARE)/kio/servicemenus/virtualdrive-mount.desktop
> install -Dm644 data/virtualdrive-servicemenu.desktop $(SHARE)/kservices5/ServiceMenus/virtualdrive-mount.desktop
> install -Dm644 data/virtualdrive.svg $(SHARE)/icons/hicolor/scalable/apps/virtualdrive.svg
> for s in $(SIZES); do install -Dm644 data/icons/icon-$$s.png $(SHARE)/icons/hicolor/$${s}x$${s}/apps/virtualdrive.png; done

uninstall:
> rm -f $(DESTDIR)$(PREFIX)/bin/virtualdrive
> rm -f $(SHARE)/applications/virtualdrive.desktop
> rm -f $(SHARE)/kio/servicemenus/virtualdrive-mount.desktop
> rm -f $(SHARE)/kservices5/ServiceMenus/virtualdrive-mount.desktop
> rm -f $(SHARE)/icons/hicolor/scalable/apps/virtualdrive.svg
> for s in $(SIZES); do rm -f $(SHARE)/icons/hicolor/$${s}x$${s}/apps/virtualdrive.png; done

.PHONY: install uninstall
