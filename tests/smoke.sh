#!/usr/bin/env bash
#
# gebert duman testi — sahte süreçler açar, gebertir, doğrular.
# Gerçek sistem süreçlerine dokunmaz: hedefler "gebert-test-*" adlıdır.
#
set -uo pipefail
set +m 2>/dev/null   # "Terminated: 15" iş bildirimlerini sustur
cd "$(dirname "$0")/.." || exit 1
GEBERT="./bin/gebert"
PASS=0; FAIL=0

ok()   { PASS=$((PASS+1)); printf '  \033[32m✔\033[0m %s\n' "$1"; }
no()   { FAIL=$((FAIL+1)); printf '  \033[31m✘\033[0m %s\n' "$1"; }
check(){ if [ "$2" = "$3" ]; then ok "$1"; else no "$1 (beklenen: $3, gelen: $2)"; fi; }

spawn() { ( exec -a "$1" tail -f /dev/null ) & disown 2>/dev/null || true; }
alive() { ps -A -o args= -ww 2>/dev/null | grep -c "^$1" ; }

printf '\033[1mgebert duman testi\033[0m\n'

bash -n "$GEBERT" && ok "sözdizimi geçerli" || no "sözdizimi bozuk"

spawn gebert-test-alfa
spawn gebert-test-alfa
spawn gebert-test-beta
sleep 0.5

check "iki grup listelendi" \
  "$($GEBERT -l gebert-test 2>/dev/null | grep -c 'süreç')" "2"

check "kuru çalışma kimseyi öldürmedi" \
  "$($GEBERT -n -y gebert-test >/dev/null 2>&1; alive gebert-test)" "3"

check "etkileşimsiz + çok grup -> hata" \
  "$($GEBERT gebert-test >/dev/null 2>&1; echo $?)" "1"

check "tek grup gebertildi" \
  "$($GEBERT -y gebert-test-beta >/dev/null 2>&1; sleep 0.3; alive gebert-test-beta)" "0"

check "kalan grup gebertildi" \
  "$($GEBERT -y gebert-test >/dev/null 2>&1; sleep 0.3; alive gebert-test)" "0"

check "eşleşme yok -> rc 1" \
  "$($GEBERT boyle-bir-sey-yok-12345 >/dev/null 2>&1; echo $?)" "1"

check "korumalı süreç atlandı" \
  "$($GEBERT -y launchd >/dev/null 2>&1; echo $?)" "1"

# SIGTERM yutan süreç SIGKILL ile gitmeli
( trap '' TERM; exec -a gebert-test-inatci tail -f /dev/null ) & disown 2>/dev/null || true
sleep 0.4
check "SIGTERM yutana SIGKILL uygulandı" \
  "$($GEBERT -y -t 1 gebert-test-inatci >/dev/null 2>&1; sleep 0.3; alive gebert-test-inatci)" "0"

# ebeveyn + çocuk
( exec -a gebert-test-baba bash -c 'tail -f /dev/null; true' ) & disown 2>/dev/null || true
sleep 0.5
check "alt süreçler de toplandı" \
  "$($GEBERT -n gebert-test-baba 2>/dev/null | grep -c 'alt süreç')" "1"
$GEBERT -y gebert-test-baba >/dev/null 2>&1

printf '\n%s geçti, %s kaldı\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
