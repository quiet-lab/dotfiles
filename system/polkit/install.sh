#!/usr/bin/env bash
# Установка правила polkit 50-<пользователь>-admin.rules (README рядом):
# в шаблон 50-user-admin.rules подставляется пользователь станции
# (system/lib/station-user.sh).
# Права root сценарий получает сам через sudo -A (окно Quickshell askpass).
# polkitd перечитывает /etc/polkit-1/rules.d сам, перезапуск не нужен.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source-path=SCRIPTDIR source=../lib/station-user.sh
. "$here/../lib/station-user.sh"
station_user_init
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rules="$tmp/50-$station_user-admin.rules"
station_render "$here/50-user-admin.rules" "$rules"
sudo -A -p 'установить правило polkit для пользователя станции' \
    install -m 0644 -o root -g root "$rules" "/etc/polkit-1/rules.d/50-$station_user-admin.rules"
