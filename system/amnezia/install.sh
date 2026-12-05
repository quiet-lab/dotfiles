#!/usr/bin/env bash
# Установка туннеля AmneziaWG с маршрутизацией по адресу назначения
# (устройство — docs/amnezia-split-tunnel.md, решение — docs/decisions/0009).
#
# Действия:
#   files   разложить сценарии в /usr/local/sbin, списки и шаблон
#           в /etc/amnezia, drop-in awg-quick@amn0 (журнал рукопожатий,
#           действует со следующего перезапуска службы), настройку
#           NetworkManager в conf.d, правило
#           /etc/sudoers.d/amn-switch и собрать
#           /etc/amnezia/amneziawg/amn0.conf из хранилища AmneziaVPN, а если
#           страна выбрана через amn-country — заново из нынешнего конфига
#           и шаблона
#   switch  перейти с приложения AmneziaVPN на awg-quick@amn0 — то же, что
#           sudo /usr/local/sbin/amn-switch (запускается пользователем
#           из терминала, пароль не спрашивается)
#   revert  вернуть приложение: выключить awg-quick@amn0.service, вернуть
#           соединению work маршрут по умолчанию, включить AmneziaVPN.service
#   status  состояние служб, правила, таблица 100, размер набора zones
#
# Права root сценарий получает сам через sudo -A (окно Quickshell askpass):
#   system/amnezia/install.sh files
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script="$here/$(basename "$0")"
askpass=${SUDO_ASKPASS:-$HOME/.local/bin/handmade-scripts/sudo-askpass}
action=${1:-}

need_root() {
    [ "$(id -u)" -eq 0 ] && return 0
    if [ ! -x "$askpass" ]; then
        echo "не найдена обёртка askpass: $askpass" >&2
        exit 1
    fi
    exec env SUDO_ASKPASS="$askpass" sudo -A \
        -p "Туннель AmneziaWG: действие $action сценария system/amnezia/install.sh" \
        -- "$script" "$@"
}

case "$action" in
files)
    need_root "$@"
    install -d -m 0755 /etc/amnezia
    install -d -m 0700 /etc/amnezia/amneziawg
    for f in amn-export-config amn-apply-config amn-zones-update amn-route amn-switch; do
        install -m 0755 -o root -g root "$here/$f" "/usr/local/sbin/$f"
    done
    for f in amn.nft amn0.conf.template countries.txt bypass.txt; do
        install -m 0644 -o root -g root "$here/$f" "/etc/amnezia/$f"
    done
    # Список доменов прежней установки больше не используется.
    rm -f /etc/amnezia/domains.txt
    install -D -m 0644 -o root -g root \
        "$here/awg-quick@amn0.service.d/50-log-verbose.conf" \
        /etc/systemd/system/awg-quick@amn0.service.d/50-log-verbose.conf
    systemctl daemon-reload
    install -D -m 0644 -o root -g root \
        "$here/../NetworkManager/conf.d/90-amn0-unmanaged.conf" \
        /etc/NetworkManager/conf.d/90-amn0-unmanaged.conf
    nmcli general reload conf
    # В правило подставляется пользователь станции (system/lib/station-user.sh).
    # shellcheck source-path=SCRIPTDIR source=../lib/station-user.sh
    . "$here/../lib/station-user.sh"
    station_user_init
    sudoers=$(mktemp)
    station_render "$here/../sudo/sudoers.d/amn-switch" "$sudoers"
    visudo -c -f "$sudoers"
    install -m 0440 -o root -g root "$sudoers" /etc/sudoers.d/amn-switch
    rm -f "$sudoers"
    # Страну, выбранную через amn-country (файл country.json), конфиг из
    # приложения не перезаписывает: в хранилище приложения остаётся прежняя.
    # Нынешний конфиг тогда только заново подставляется в шаблон.
    if [ -e /etc/amnezia/country.json ]; then
        /usr/local/sbin/amn-export-config --rerender
    else
        /usr/local/sbin/amn-export-config
    fi
    ;;
switch)
    # Без need_root: правило sudoers.d/amn-switch пускает только сам сценарий.
    [ "$(id -u)" -eq 0 ] && exec /usr/local/sbin/amn-switch "${@:2}"
    exec sudo -n /usr/local/sbin/amn-switch "${@:2}"
    ;;
revert)
    need_root "$@"
    systemctl disable --now awg-quick@amn0.service
    nmcli connection modify work ipv4.never-default no
    # Изменение профиля действует на активное соединение после переподъёма.
    if nmcli -t -f NAME connection show --active | grep -qxF work; then
        nmcli connection up work
    fi
    systemctl enable --now AmneziaVPN.service
    ;;
status)
    need_root "$@"
    systemctl is-enabled AmneziaVPN.service awg-quick@amn0.service || true
    systemctl is-active AmneziaVPN.service awg-quick@amn0.service || true
    ip -4 rule
    ip -4 route show table 100
    for field in latest-handshakes transfer; do
        awg show amn0 "$field" 2>/dev/null | sed "s/^[^[:space:]]*/$field/" || true
    done
    echo "элементов zones: $(/usr/local/sbin/amn-zones-update --count 2>/dev/null || echo нет таблицы)"
    ;;
*)
    # Справка — шапка файла: комментарии после строки #!, до первой иной.
    awk 'NR > 1 && !/^#/ { exit } NR > 1 { sub(/^# ?/, ""); print }' "$script"
    exit 2
    ;;
esac
