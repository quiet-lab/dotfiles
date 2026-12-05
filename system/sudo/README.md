# /etc/sudo.conf

`sudo.conf` — копия системного `/etc/sudo.conf` (пакет sudo) с одной добавленной
строкой (`@HOME@` — домашний каталог пользователя станции, его подставляет
`install.sh`):

```
Path askpass @HOME@/.local/bin/handmade-scripts/sudo-askpass
```

С ней `sudo -A` запускает окно ввода пароля Quickshell (спецификация
qs-askpass) и без переменной `SUDO_ASKPASS`. Переменная задана и в окружении
сессии (`hyprland.lua`, `~/.profile`); если она есть, sudo берёт её, а не строку
из `sudo.conf`.

## Подстановка пользователя станции

Файлы каталога хранят заполнители: `@USER@` — пользователь станции,
`@HOME@` — его домашний каталог. `install.sh` подставляет того, кто запускает
установку (при запуске через sudo — `SUDO_USER`, явно — переменная
`STATION_USER`), и его каталог из `getent passwd`
([`../lib/station-user.sh`](../lib/station-user.sh)); правила пользователя
ставятся под именами `/etc/sudoers.d/<пользователь>-read-dirs`
и `<пользователь>-prlimit`. Ниже `<пользователь>` — пользователь станции.

chezmoi каталог `system/` не применяет, файлы ставит `install.sh` с правами
root (`sudo -A`): без аргументов — все, аргументы `sudo.conf`, `read-dirs`,
`prlimit` — выбранные.

```bash
system/sudo/install.sh sudo.conf
```

Проверка — окно должно появиться и при пустой переменной:

```bash
sudo -k
env -u SUDO_ASKPASS sudo -A -p 'Проверка окна askpass' true
```

Файл помечен в пакете sudo как файл настройки, поэтому при обновлении пакета
pacman не перезаписывает его, а кладёт рядом `/etc/sudo.conf.pacnew`. Новую
версию из `.pacnew` нужно сверить с этой копией, перенести строку `Path askpass`
и обновить копию в репозитории.

# /etc/sudoers.d/<пользователь>-read-dirs

`sudoers.d/user-read-dirs` — правило, по которому пользователь станции без
пароля выполняет с правами root команды чтения каталогов и файлов: `du`, `ls`,
`stat`, `tree`, `find`, `cat`, `btrfs filesystem du`, `btrfs filesystem usage`,
`btrfs subvolume list`, `btrfs subvolume show`. Нужно агенту, чтобы считать
размеры, искать и читать файлы с чужими правами (например, прежний корень
Ubuntu в `~/ubuntu`), не спрашивая пароль на каждую команду. Аргументы `find`
правило не ограничивает, поэтому `find -delete` и `find -exec` тоже проходят
без пароля. Команды записи (`rm`, `cp`, `mv`, `install`, `tee`) в правило
не входят и идут через `sudo -A -p`.

Установка:

```bash
system/sudo/install.sh read-dirs
```

Проверка: `sudo -n du -xsh /root` выполняется без окна пароля.

Три неверных ввода пароля подряд (в том числе пустых, если окно показали
с обрезанной подсказкой и пароль ввели не туда) включают блокировку
pam_faillock на 10 минут: sudo отвечает «Попробуйте ещё раз» и на верный
пароль. Состояние — `faillock --user $USER`, сброс раньше срока —
`faillock --user <пользователь> --reset` с правами root.

# /etc/sudoers.d/<пользователь>-prlimit

`sudoers.d/user-prlimit` — правило, по которому пользователь станции без
пароля выполняет `prlimit` с правами root: замеры служб на io_uring снимают
предел заблокированной памяти (`RLIMIT_MEMLOCK`) уже запущенному процессу,
а поднять предел выше жёсткого потолка может только root. Аргументы правило
не ограничивает.

Установка:

```bash
system/sudo/install.sh prlimit
```

Проверка: `sudo -n prlimit --pid $$ --memlock` печатает пределы без окна пароля.

# /etc/sudoers.d/amn-switch

`sudoers.d/amn-switch` — правило, по которому пользователь станции без пароля
выполняет с правами root команды туннелей станции, каждую только с точными
аргументами ([`docs/amnezia-split-tunnel.md`](../../docs/amnezia-split-tunnel.md)):

- `/usr/local/sbin/amn-switch` без аргументов и с `--signal` — переход
  с приложения AmneziaVPN, его пользователь выполняет сам в терминале;
- `systemctl start`, `stop`, `restart` для `awg-quick@amn0` — меню значка
  `amn0` в трее панели;
- `awg show amn0 endpoints` и `awg show amn0 latest-handshakes` — окно
  сведений `amn0` (без ключей);
- `/usr/local/sbin/amn-zones-update --count` и `--force` — число элементов
  набора `zones` и обновление списков стран;
- `/usr/local/sbin/amn-apply-config` без аргументов — смена страны туннеля,
  конфиг на стандартном вводе;
- `/usr/local/sbin/net-profile backup` и `/usr/local/sbin/net-profile main` —
  переход между профилями сети из меню значков туннелей.

Сценарии принадлежат root и пользователю на запись не доступны. Ставит
правило `system/amnezia/install.sh files` с той же подстановкой пользователя
станции после проверки `visudo -c -f`.

Проверка: `sudo -n -l` перечисляет эти команды без окна пароля, а
`sudo -n /usr/local/sbin/net-profile foo` отказывает, не запуская сценарий.
