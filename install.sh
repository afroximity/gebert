#!/bin/sh
#
# gebert kurulum betiği — macOS + Linux
#
#   sh install.sh                 # otomatik yer seç
#   PREFIX=~/.local sh install.sh # belirli bir yere
#   sh install.sh --uninstall     # kaldır
#
set -eu

SRC_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
UNINSTALL=0
[ "${1:-}" = "--uninstall" ] && UNINSTALL=1

say() { printf '%s\n' "$*"; }
die() { printf 'gebert kurulum: %s\n' "$*" >&2; exit 1; }

pick_bindir() {
  if [ -n "${PREFIX:-}" ]; then printf '%s/bin' "$PREFIX"; return; fi
  for d in /usr/local/bin /opt/homebrew/bin "$HOME/.local/bin" "$HOME/bin"; do
    [ -d "$d" ] && [ -w "$d" ] && { printf '%s' "$d"; return; }
  done
  printf '%s/.local/bin' "$HOME"
}

BINDIR="$(pick_bindir)"

if [ "$UNINSTALL" -eq 1 ]; then
  removed=0
  for d in /usr/local/bin /opt/homebrew/bin "$HOME/.local/bin" "$HOME/bin" "${PREFIX:-/nonexistent}/bin"; do
    if [ -e "$d/gebert" ]; then rm -f "$d/gebert" && say "silindi: $d/gebert" && removed=1; fi
  done
  [ "$removed" -eq 1 ] || say "kurulu bir gebert bulunamadı."
  exit 0
fi

[ -f "$SRC_DIR/bin/gebert" ] || die "bin/gebert bulunamadı ($SRC_DIR)"

mkdir -p "$BINDIR" || die "$BINDIR oluşturulamadı"
install -m 0755 "$SRC_DIR/bin/gebert" "$BINDIR/gebert" 2>/dev/null \
  || { cp "$SRC_DIR/bin/gebert" "$BINDIR/gebert" && chmod 0755 "$BINDIR/gebert"; } \
  || die "$BINDIR/gebert yazılamadı (sudo gerekebilir)"
say "kuruldu: $BINDIR/gebert"

# --- tamamlamalar (varsa kur, yoksa sessizce geç)
for d in \
  "${PREFIX:-/usr/local}/etc/bash_completion.d" \
  /usr/local/etc/bash_completion.d \
  /etc/bash_completion.d \
  "$HOME/.local/share/bash-completion/completions"
do
  if [ -d "$d" ] && [ -w "$d" ]; then
    cp "$SRC_DIR/completions/gebert.bash" "$d/gebert" 2>/dev/null && say "bash tamamlama: $d/gebert"
    break
  fi
done

for d in \
  "${PREFIX:-/usr/local}/share/zsh/site-functions" \
  /usr/local/share/zsh/site-functions \
  /opt/homebrew/share/zsh/site-functions \
  "$HOME/.local/share/zsh/site-functions"
do
  if [ -d "$d" ] && [ -w "$d" ]; then
    cp "$SRC_DIR/completions/_gebert" "$d/_gebert" 2>/dev/null && say "zsh tamamlama: $d/_gebert"
    break
  fi
done

case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) say ""
     say "!  $BINDIR PATH'te değil. Kabuk profiline ekle:"
     say "     export PATH=\"$BINDIR:\$PATH\"" ;;
esac

say ""
say "hazır:  gebert --help"
