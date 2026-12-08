# gebert

> Find it, pick it, kill it.

Tired of hunting for a pid before `kill`, of `pkill` hitting the wrong thing, of `killall` answering "no matching processes"? Run **`gebert spotify`**. It searches case-insensitively, groups matches by application, asks only when the match is ambiguous, and then makes sure the process is gone.

macOS and Linux. Single file, zero dependencies, runs on the stock bash 3.2 that ships with macOS.

The name is Turkish for "kill it dead". The tool's own messages are in Turkish; `gebert --help` explains every option.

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

In the output above: 7 child processes were collected, 9 processes were killed with SIGTERM, and the last example shows the picker that opens when three process groups match.

## Install

```sh
git clone https://github.com/afroximity/gebert.git
cd gebert
sh install.sh
```

`install.sh` picks the first writable location: `/usr/local/bin` → `/opt/homebrew/bin` → `~/.local/bin` → `~/bin`. To choose it yourself:

```sh
PREFIX=~/.local sh install.sh      # ~/.local/bin/gebert
make install PREFIX=/usr/local     # with the Makefile
make link                          # development: symlink
sh install.sh --uninstall          # remove
```

The install script also places bash and zsh completions when it finds a suitable directory.

You can use the file directly as well. `bin/gebert` works on its own:

```sh
curl -fsSL https://raw.githubusercontent.com/afroximity/gebert/main/bin/gebert \
  -o ~/.local/bin/gebert && chmod +x ~/.local/bin/gebert
```

## Usage

```
gebert <pattern> [pattern...]   kill processes matching the pattern (case-insensitive)
gebert :3000                    kill whatever holds that port
gebert -l <pattern>             list only, touch nothing
```

| Option | What it does |
|---|---|
| `-y, --yes` | Do not ask, kill everything that matches |
| `-l, --list` | List and exit |
| `-n, --dry-run` | Show what would happen, do nothing |
| `-9, --hard` | Skip SIGTERM, send SIGKILL directly |
| `-a, --all` | Also show weak matches (found only in arguments) |
| `-p, --port <n>` | Search by port number (same as the `:3000` shorthand) |
| `-f, --force` | Also target protected system processes |
| `-s, --self` | Include your own shell and its parent processes |
| `-t, --grace <sec>` | Wait after SIGTERM, default `2` |
| `-h, --help` · `-V, --version` | Help / version |

Multiple patterns are combined with **or**: `gebert spotify slack` finds both. Quote names that contain spaces: `gebert "google chrome"`.

## How it works

1. **Search.** The pattern is matched as plain text, case-insensitively, against both the process name and the full command line.
2. **Rank.** An exact name match comes first, a name that contains the pattern second, a match found only in the arguments last. When strong matches exist, weak ones are hidden; `-a` shows them.
3. **Group.** `.app` bundles are recognised: `Google Chrome Helper (Renderer)` joins the `Google Chrome` group, so 34 helper processes appear as one line.
4. **Ask, only when needed.** A single remaining group is killed directly. With several groups an arrow-key menu opens with only the top group preselected; `a` selects all. If a process belongs to another user, it asks for confirmation once.
5. **Collect descendants.** The full process tree of each target is included, so no child is left orphaned.
6. **Make sure.** SIGTERM → wait `--grace` seconds → SIGKILL for anything still alive. If permissions are insufficient, it offers to retry with `sudo`.

### Menu keys

`↑`/`↓` or `j`/`k` move · `space` toggle · `a` all · `d` none · `enter` kill · `q`/`esc` cancel

## Safety net

- **pid 1 is never killed.** No flag changes that.
- **Protected list:** `launchd`, `kernel_task`, `systemd`, `init`, `WindowServer`, `loginwindow`, `systemd-journald`, `systemd-udevd`. Skipped unless `--force` is given.
- **Your own shell is excluded.** The process running `gebert` and all of its ancestors, including your terminal, do not match by default. Use `-s` if you really want them.
- **Processes owned by another user require confirmation** unless `-y` is given.
- **`-n` shows everything and does nothing.** Run it first when in doubt.

Things that are not protected but can still hurt (`Dock`, `Finder`, `sshd`) are not blocked. `gebert` does not know what you intend; it only keeps you out of the obvious traps.

## Known limitation

If a process is managed by launchd (macOS) or systemd (Linux) with `KeepAlive` or `Restart=always`, `gebert` kills it and the service manager brings it back within seconds. To stop it permanently use `launchctl bootout` or `systemctl stop`. `gebert` deliberately does not take that over.

## Development

```sh
make check      # bash -n + shellcheck (if installed) + smoke test
bash tests/smoke.sh
```

The smoke test only touches fake processes it starts itself, named `gebert-test-*`.

## Environment variables

| Variable | Effect |
|---|---|
| `GEBERT_GRACE` | Default grace period (same as `--grace`) |
| `NO_COLOR` | Disables colours |

## License

MIT
