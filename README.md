# gebert

> Ara, bul, gebert.

`kill` için pid aramaktan, `pkill`in yanlış şeyi vurmasından, `killall`ın "no matching processes"
demesinden bıktıysan: **`gebert spotify`**. Harf duyarsız arar, uygulamaya göre gruplar,
kafa karıştıracaksa sorar, sonra kesin öldürür.

macOS ve Linux. Tek dosya, sıfır bağımlılık, macOS'un stok bash 3.2'siyle çalışır.

```console
$ gebert spotify
  ↳ 7 alt süreç de toplandı
✔ Spotify — 9 süreç gebertildi (9 TERM)

$ gebert :3000
✔ node — 1 süreç gebertildi (1 TERM)

$ gebert chrome
3 süreç grubu eşleşti — boşluk seç · a hepsi · enter gebert · q vazgeç
❯ ◉ Google Chrome         34 süreç  afroximity  /Applications/Google Chrome.app/Contents/…
  ◯ chromedriver           1 süreç  afroximity  /opt/homebrew/bin/chromedriver --port=9515
  ◯ chrome-remote-desk…    2 süreç  root        /opt/google/chrome-remote-desktop/…
```

## Kurulum

```sh
git clone https://github.com/<kullanıcı>/gebert.git
cd gebert
sh install.sh
```

`install.sh` yazılabilir ilk yeri seçer: `/usr/local/bin` → `/opt/homebrew/bin` →
`~/.local/bin` → `~/bin`. Kendin seçmek istersen:

```sh
PREFIX=~/.local sh install.sh      # ~/.local/bin/gebert
make install PREFIX=/usr/local     # Makefile ile
make link                          # geliştirme: sembolik bağ
sh install.sh --uninstall          # kaldır
```

Kurulum betiği bash/zsh tamamlamalarını da uygun bir dizin bulursa yerleştirir.

Dosyayı doğrudan da kullanabilirsin — `bin/gebert` tek başına çalışır:

```sh
curl -fsSL https://raw.githubusercontent.com/<kullanıcı>/gebert/main/bin/gebert \
  -o ~/.local/bin/gebert && chmod +x ~/.local/bin/gebert
```

## Kullanım

```
gebert <desen> [desen...]    desene uyan süreçleri gebertir (harf duyarsız)
gebert :3000                 o portu tutan neyse onu gebertir
gebert -l <desen>            sadece listeler, kimseye dokunmaz
```

| Seçenek | Ne yapar |
|---|---|
| `-y, --yes` | Soru sorma, eşleşen her şeyi gebert |
| `-l, --list` | Listele ve çık |
| `-n, --dry-run` | Ne yapacağını göster, yapma |
| `-9, --hard` | SIGTERM'i atla, doğrudan SIGKILL |
| `-a, --all` | Zayıf eşleşmeleri de göster (sadece argümanlarda geçenler) |
| `-p, --port <n>` | Port numarasıyla ara (`:3000` kısayoluyla aynı) |
| `-f, --force` | Korumalı sistem süreçlerini de hedefle |
| `-s, --self` | Kendi kabuğunu ve üst süreçlerini de hedefe dahil et |
| `-t, --grace <sn>` | SIGTERM sonrası bekleme, varsayılan `2` |
| `-h, --help` · `-V, --version` | Yardım / sürüm |

Birden fazla desen **veya** mantığıyla çalışır — `gebert spotify slack` ikisini de bulur.
Boşluklu isim için tırnak: `gebert "google chrome"`.

## Nasıl çalışıyor

1. **Arar.** Deseni hem süreç adında hem tam komut satırında, harf duyarsız, düz metin olarak arar.
2. **Sıralar.** Ad birebir eşleşiyorsa en üstte, ad içinde geçiyorsa ortada, sadece
   argümanlarda geçiyorsa en altta. Güçlü eşleşme varsa zayıflar gizlenir — `-a` ile görürsün.
3. **Gruplar.** `.app` paketlerini tanır: `Google Chrome Helper (Renderer)` da
   `Google Chrome` grubuna girer. 34 yardımcı süreci tek satırda görürsün.
4. **Sorar — gerekiyorsa.** Tek grup kaldıysa doğrudan gebertir. Birden fazlaysa ok tuşlu menü
   açar; sadece en tepedeki grup seçili gelir, `a` ile hepsini seçersin. Başkasına ait süreç
   varsa bir kez onay ister.
5. **Alt süreçleri toplar.** Hedefin bütün soy ağacını çıkarır, hiçbir çocuk öksüz kalmaz.
6. **Kesin öldürür.** SIGTERM → `--grace` saniye bekle → hâlâ nefes alana SIGKILL.
   İzin yetmezse `sudo` ile tekrar denemeyi teklif eder.

### Menü tuşları

`↑`/`↓` veya `j`/`k` gez · `boşluk` seç/bırak · `a` hepsi · `d` hiçbiri · `enter` gebert · `q`/`esc` vazgeç

## Güvenlik ağı

- **pid 1 asla öldürülmez.** Hiçbir bayrakla.
- **Korumalı liste:** `launchd`, `kernel_task`, `systemd`, `init`, `WindowServer`,
  `loginwindow`, `systemd-journald`, `systemd-udevd`. `--force` olmadan atlanır.
- **Kendi kabuğun hedef dışı.** `gebert`i çalıştıran süreç ve bütün üst süreçleri (terminalin
  dahil) varsayılan olarak eşleşmez. Gerçekten istiyorsan `-s`.
- **Başkasının süreci varsa onay ister** — `-y` verilmediyse.
- **`-n` her şeyi gösterir, hiçbir şey yapmaz.** Emin değilsen önce onu çalıştır.

Korumalı olmayan ama canını yakabilecek şeyler (`Dock`, `Finder`, `sshd`) engellenmez —
`gebert` senin ne istediğini bilmiyor, sadece açık bir tuzağa düşmeni engelliyor.

## Bilinen sınır

launchd (macOS) ya da systemd (Linux) tarafından `KeepAlive`/`Restart=always` ile
yönetilen bir süreci gebertirsen, gebertir — ve servis yöneticisi onu saniyeler içinde geri
getirir. Kalıcı olarak susturmak istiyorsan `launchctl bootout` / `systemctl stop` gerekir.
`gebert` bunu devralmıyor, bilerek.

## Geliştirme

```sh
make check      # bash -n + shellcheck (varsa) + duman testi
bash tests/smoke.sh
```

Duman testi yalnızca kendi açtığı `gebert-test-*` adlı sahte süreçlere dokunur.

## Ortam değişkenleri

| Değişken | Etki |
|---|---|
| `GEBERT_GRACE` | Varsayılan bekleme süresi (`--grace` ile aynı) |
| `NO_COLOR` | Renkleri kapatır |

---

**English:** `gebert` ("kill it dead" in Turkish) is a case-insensitive process hunter for
macOS and Linux. It searches process names and full command lines, groups matches by
application (including `.app` helper processes), shows an arrow-key picker only when the
match is ambiguous, expands to the full descendant tree, then escalates SIGTERM → SIGKILL
with a `sudo` retry offer. Single file, no dependencies, works with macOS's stock bash 3.2.
The interface is Turkish; `gebert --help` explains everything.

## Lisans

MIT
