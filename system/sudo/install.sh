#!/usr/bin/env bash
# Установка /etc/sudo.conf и правил sudoers пользователя станции (README
# рядом). В копии файлов подставляется пользователь станции и его домашний
# каталог (system/lib/station-user.sh); правила ставятся под именами
# /etc/sudoers.d/<пользователь>-read-dirs и <пользователь>-prlimit после
# проверки visudo -c -f. Правило amn-switch ставит system/amnezia/install.sh.
#
# Использование:
#   system/sudo/install.sh [sudo.conf] [read-dirs] [prlimit]
# Без аргументов ставится всё. Права root сценарий получает сам через
# sudo -A (окно Quickshell askpass).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source-path=SCRIPTDIR source=../lib/station-user.sh
. "$here/../lib/station-user.sh"
station_user_init
[ "$#" -gt 0 ] || set -- sudo.conf read-dirs prlimit
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for item in "$@"; do
    case "$item" in
    sudo.conf)
        station_render "$here/sudo.conf" "$tmp/sudo.conf"
        sudo -A -p 'Установка /etc/sudo.conf со строкой Path askpass' \
            install -m 0644 -o root -g root "$tmp/sudo.conf" /etc/sudo.conf
        ;;
    read-dirs | prlimit)
        rule="$tmp/$station_user-$item"
        station_render "$here/sudoers.d/user-$item" "$rule"
        visudo -c -f "$rule"
        sudo -A -p "Установка правила sudoers $station_user-$item" \
            install -m 0440 -o root -g root "$rule" "/etc/sudoers.d/$station_user-$item"
        ;;
    *)
        echo "неизвестный файл: $item (sudo.conf, read-dirs, prlimit)" >&2
        exit 2
        ;;
    esac
done
