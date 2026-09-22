PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
ZSHDIR ?= $(PREFIX)/share/zsh/site-functions
BASHDIR ?= $(PREFIX)/etc/bash_completion.d

.PHONY: install uninstall link check clean

install:
	@install -d "$(BINDIR)"
	@install -m 0755 bin/gebert "$(BINDIR)/gebert"
	@echo "kuruldu: $(BINDIR)/gebert"
	@[ -d "$(ZSHDIR)" ]  && install -m 0644 completions/_gebert "$(ZSHDIR)/_gebert"  && echo "zsh tamamlama: $(ZSHDIR)/_gebert"   || true
	@[ -d "$(BASHDIR)" ] && install -m 0644 completions/gebert.bash "$(BASHDIR)/gebert" && echo "bash tamamlama: $(BASHDIR)/gebert" || true

uninstall:
	@rm -f "$(BINDIR)/gebert" "$(ZSHDIR)/_gebert" "$(BASHDIR)/gebert"
	@echo "kaldırıldı."

link:
	@install -d "$(BINDIR)"
	@ln -sf "$(CURDIR)/bin/gebert" "$(BINDIR)/gebert"
	@echo "sembolik bağ: $(BINDIR)/gebert -> $(CURDIR)/bin/gebert"

check:
	@bash -n bin/gebert && echo "sözdizimi: tamam"
	@command -v shellcheck >/dev/null 2>&1 && shellcheck -S warning bin/gebert install.sh || echo "shellcheck yok, atlandı"
	@bash tests/smoke.sh
