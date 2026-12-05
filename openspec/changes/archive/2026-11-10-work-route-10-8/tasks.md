## 1. Код и профиль

- [x] 1.1 `scripts/tunnelinfo`: строка и запрос маршрута 10.0.0.0/8.
- [x] 1.2 Профиль `work`: `nmcli connection modify work -ipv4.routes "<рабочая подсеть /16> <шлюз рабочей сети>"`, маршрут в живой таблице удалён без переподключения.

## 2. Проверка

- [x] 2.1 Агент: таблица main, достижимость шлюза рабочей сети, IPC `info work` и `shown`, `state`.

## 3. Спецификации и документация

- [x] 3.1 Дельта qs-tray-lang, `openspec validate work-route-10-8 --strict`.
- [x] 3.2 `docs/amnezia-split-tunnel.md`.
