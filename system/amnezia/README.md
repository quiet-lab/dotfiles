# Туннель AmneziaWG (`/etc/amnezia`, `/usr/local/sbin`)

Устройство, ограничения и порядок починки — [`docs/amnezia-split-tunnel.md`](../../docs/amnezia-split-tunnel.md),
решение — [`docs/decisions/0009`](../../docs/decisions/0009-amneziawg-split-by-destination.md).

| Файл | Куда ставится | Что это |
|---|---|---|
| `amn-export-config` | `/usr/local/sbin` | сборка `amn0.conf` из хранилища AmneziaVPN и шаблона; при выгрузке удаляет `country.json`; если страна выбрана в панели, `install.sh` и `amn-switch` вызывают его с `--rerender` — нынешний конфиг заново подставляется в шаблон |
| `amn-apply-config` | `/usr/local/sbin` | установка конфига страны из стандартного ввода (JSON от `amn-country set`): проверка по шаблону, перезапуск, откат; при запасном профиле сети — отказ |
| `awg-quick@amn0.service.d/50-log-verbose.conf` | `/etc/systemd/system/awg-quick@amn0.service.d` | подробный журнал amneziawg-go для состояния «связи нет» в трее |
| `amn-zones-update` | `/usr/local/sbin` | загрузка таблицы nftables `inet amn` с наборами `zones` (адреса напрямую) и `bypass` |
| `amn-route` | `/usr/local/sbin` | правило метки, таблица 100 и DNS канала (все имена, кроме зон маршрутизатора) (ловушки `awg-quick`) |
| `amn-switch` | `/usr/local/sbin` | переход с приложения на `awg-quick@amn0` с проверкой и откатом; ставит основной профиль сети |
| `../sudo/sudoers.d/amn-switch` | `/etc/sudoers.d` (0440) | без пароля команды с точными аргументами (состав — [`../sudo/README.md`](../sudo/README.md)): `amn-switch`, управление `awg-quick@amn0`, сведения и действия значков туннелей в трее панели, переход между профилями сети `net-profile backup` и `net-profile main` |
| `install.sh` | не ставится | установка файлов, переход, возврат, состояние |
| `amn0.conf.template` | `/etc/amnezia` | шаблон конфига без ключей |
| `amn.nft` | `/etc/amnezia` | таблица `inet amn` без элементов наборов |
| `countries.txt`, `bypass.txt` | `/etc/amnezia` | страны и адреса, которые идут напрямую |
| `work-net.conf` | `/etc/amnezia`, не из репозитория | адреса рабочей сети станции (формат — ниже) |
| `../NetworkManager/conf.d/90-amn0-unmanaged.conf` | `/etc/NetworkManager/conf.d` | NetworkManager не управляет `amn0` |

Сценарии выполняются от root из ловушек `awg-quick`, поэтому лежат
в `/usr/local/sbin`, а не в `~/.local/bin/handmade-scripts`: код, который
исполняет root, не должен быть доступен на запись пользователю.

Пакеты (собираются из AUR, установка — `pacman -U`):

```bash
paru -G amneziawg-tools amneziawg-go
(cd amneziawg-tools && makepkg)
(cd amneziawg-go && mise exec go@latest -- makepkg -d)   # Go только на время сборки
sudo -A -p 'Установка amneziawg-tools и amneziawg-go' pacman -U --noconfirm \
    amneziawg-tools/*.pkg.tar.zst amneziawg-go/*.pkg.tar.zst
```

Переход с приложения — сценарий `amn-switch`, его запускает пользователь
в терминале: пока туннель приложения снят, а свой ещё не поднят, станция
не достаёт до сервисов за туннелем, и агент этот шаг выполнить не может.
Файлы сначала ставит `install.sh files` (права root спрашивает окно
askpass); затем сценарий без пароля (правило `sudoers.d/amn-switch`) выключает
`AmneziaVPN.service`, поднимает `awg-quick@amn0` и `work`, проверяет
результат и при отказе туннеля возвращает прямой выход; журнал —
`/var/log/amn-switch.log`, повторный запуск безопасен:

```bash
system/amnezia/install.sh files
sudo /usr/local/sbin/amn-switch
system/amnezia/install.sh status
```

Ключ `--signal` после подъёма `work` даёт сигнал duty `studio-tunnel-up`
от пользователя, запустившего `sudo`. Проект-адресат и, при необходимости,
путь к `signals.py` — в файле данных этого пользователя
`~/.config/amn-switch/signal.conf` (вне репозитория, строки `project=<корень
репозитория>` и необязательная `signals_py=<путь>`; без неё путь печатает
`<project>/.duty/plugin-root.sh`). Нет файла — сигнал не даётся, итог
сценария сообщает ошибку.

Адреса рабочей сети станции в репозиторий не входят: их хранит файл данных
`/etc/amnezia/work-net.conf` (root, 0644), строки `ключ=значение`, адреса
IPv4 через пробел, от `#` до конца строки — комментарий, повторённые строки
ключа складываются; файл читается как
данные и не исполняется:

```ini
# узлы рабочей сети, до которых amn-switch проверяет связь после подъёма work;
# по первому адресу самопроверка печатает маршрут
check_hosts=<адрес> [<адрес> …]
# адреса, которые идут напрямую, как записи bypass.txt (сервер OpenVPN work —
# remote в ~/.config/work.vpn/work.ovpn); читает amn-zones-update
bypass=<адрес> [<адрес> …]
```

Создание — `sudo -A -p 'Адреса рабочей сети станции' install -m 0644 <файл>
/etc/amnezia/work-net.conf`, после правки `bypass` — `amn-zones-update
--reload`. Нет файла или ключа `check_hosts` — `amn-switch` не проверяет связь
и сообщает ошибку в итоге; нет ключа `bypass` — сервер OpenVPN идёт по общим
правилам маршрутизации.

Возврат приложения — `system/amnezia/install.sh revert`.

Автозапуск `work` при загрузке, ожидание туннелей перед экраном входа,
запасной профиль сети «всё через work» и сценарий перехода `net-profile` —
`../tunnels/` ([`README.md`](../tunnels/README.md)). Правило sudoers
ставит `install.sh files` этого каталога, поэтому он запускается первым.
