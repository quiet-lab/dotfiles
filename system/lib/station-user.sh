# Пользователь станции для файлов system/, которые его называют (правила
# sudoers и polkit, sudo.conf, конфиг greetd). Файлы репозитория хранят
# заполнители @USER@ и @HOME@; сценарии установки подставляют пользователя,
# который запускает установку, и его домашний каталог.
#
# Подключение из сценария установки:
#   . "$here/../lib/station-user.sh"
#   station_user_init            # задаёт station_user и station_home
#   station_render <файл> <куда> # копия файла с подставленными значениями
#
# Пользователь — STATION_USER, иначе SUDO_USER (сценарий запущен через sudo),
# иначе тот, кто запускает сценарий; root пользователем станции не бывает.

station_user_init() {
    station_user=${STATION_USER:-${SUDO_USER:-$(id -un)}}
    if [ -z "$station_user" ] || [ "$station_user" = root ]; then
        echo "пользователь станции не определён: запустите от своего имени или задайте STATION_USER" >&2
        return 1
    fi
    station_home=$(getent passwd "$station_user" | cut -d: -f6) || station_home=
    if [ -z "$station_home" ]; then
        echo "нет записи passwd для пользователя $station_user" >&2
        return 1
    fi
}

# Значение для правой части замены sed: экранируются \, & и разделитель |.
station_sed_value() {
    printf '%s' "$1" | sed 's/[\\&|]/\\&/g'
}

station_render() {
    local src=$1 dst=$2 user home
    user=$(station_sed_value "$station_user")
    home=$(station_sed_value "$station_home")
    sed -e "s|@HOME@|$home|g" -e "s|@USER@|$user|g" "$src" >"$dst"
}
