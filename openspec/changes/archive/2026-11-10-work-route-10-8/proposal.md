## Why

У соединения `work` остаётся один маршрут — 10.0.0.0/8 через шлюз рабочей сети:
маршрут на рабочую подсеть /16 входит в него и лишний. Окно сведений `work`
показывает маршрут, которого в профиле больше нет.

## What Changes

- Из профиля `work` убирается маршрут на рабочую подсеть /16.
- Окно сведений `work` показывает маршрут 10.0.0.0/8 вместо маршрута на рабочую подсеть /16.

## Capabilities

### New Capabilities

### Modified Capabilities

- `qs-tray-lang`: требование «Окно сведений туннеля».

## Impact

`dot_config/quickshell/panel/scripts/tunnelinfo`,
`docs/amnezia-split-tunnel.md`, профиль NetworkManager `work`.
