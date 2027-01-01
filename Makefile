PREFIX ?= /usr
SYSCONFDIR ?= /etc
DESTDIR ?=

DATADIR := $(PREFIX)/share/modern-cinnamon-defaults
SCHEMASDIR := $(PREFIX)/share/glib-2.0/schemas
BINDIR := $(PREFIX)/bin
SKELDIR := $(SYSCONFDIR)/skel/.config/cinnamon/spices

.PHONY: all install uninstall check

all:
	@echo "Nothing to compile. Run 'make check' to validate or 'make install' to install."

install:
	install -d "$(DESTDIR)$(SCHEMASDIR)"
	install -m 0644 schemas/zz-modern-cinnamon-defaults.gschema.override "$(DESTDIR)$(SCHEMASDIR)/"

	install -d "$(DESTDIR)$(DATADIR)/dconf"
	install -m 0644 dconf/panel-layout.dconf "$(DESTDIR)$(DATADIR)/dconf/"
	install -m 0644 dconf/theme.dconf "$(DESTDIR)$(DATADIR)/dconf/"

	install -d "$(DESTDIR)$(DATADIR)/spices"
	cp -a spices/. "$(DESTDIR)$(DATADIR)/spices/"

	install -d "$(DESTDIR)$(SKELDIR)"
	cp -a spices/. "$(DESTDIR)$(SKELDIR)/"

	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 bin/modern-cinnamon-defaults-apply "$(DESTDIR)$(BINDIR)/modern-cinnamon-defaults-apply"

	@if [ -z "$(DESTDIR)" ] && command -v glib-compile-schemas >/dev/null 2>&1; then \
		glib-compile-schemas "$(SCHEMASDIR)"; \
	fi

uninstall:
	rm -f "$(DESTDIR)$(SCHEMASDIR)/zz-modern-cinnamon-defaults.gschema.override"
	rm -rf "$(DESTDIR)$(DATADIR)"
	rm -f "$(DESTDIR)$(BINDIR)/modern-cinnamon-defaults-apply"
	@for dir in spices/*; do \
		[ -d "$$dir" ] || continue; \
		rm -rf "$(DESTDIR)$(SKELDIR)/$$(basename "$$dir")"; \
	done
	@if [ -z "$(DESTDIR)" ] && command -v glib-compile-schemas >/dev/null 2>&1; then \
		glib-compile-schemas "$(SCHEMASDIR)"; \
	fi

check:
	@python3 -c 'import glob, json, sys; files = sorted(glob.glob("spices/*/*.json")); assert files, "No spice JSON files found"; [json.load(open(f)) for f in files]; print(f"Validated {len(files)} spice JSON files.")'
	@bash -n bin/modern-cinnamon-defaults-apply
	@bash -n scripts/capture-current-defaults.sh
	@echo "Shell script syntax OK."
	@if command -v glib-compile-schemas >/dev/null 2>&1 && [ -f /usr/share/glib-2.0/schemas/org.cinnamon.gschema.xml ]; then \
		tmp=$$(mktemp -d); \
		trap 'rm -rf "$$tmp"' EXIT; \
		cp /usr/share/glib-2.0/schemas/*.xml "$$tmp/"; \
		cp schemas/zz-modern-cinnamon-defaults.gschema.override "$$tmp/"; \
		glib-compile-schemas --strict --dry-run "$$tmp"; \
		echo "GSettings schema override validated cleanly."; \
	else \
		echo "Skipping glib-compile-schemas check (org.cinnamon.gschema.xml not present)."; \
	fi
