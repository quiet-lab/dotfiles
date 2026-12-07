# Proposal

## Why

Правило Hyprland сделало непрозрачным всё окно Neovide, включая его внутренние всплывающие окна. Нужно сохранить непрозрачным только основной фон редактора, не убирая эффекты у всплывающих окон.

## What Changes

- Убрать отключение размытия из правила Neovide в Hyprland.
- Задать внутренним всплывающим окнам и меню дополнения непрозрачность 0.8 через `winblend` и `pumblend`.
- Сохранить настройки внутреннего размытия Neovide без изменений.

## Capabilities

### New Capabilities

Нет.

### Modified Capabilities

- `hyprland-config`: уточнить, что непрозрачен основной фон Neovide, а полупрозрачность и размытие внутренних всплывающих окон сохраняются.

## Impact

Правила в `dot_config/hypr/hyprland.lua`, настройки Neovide в `dot_config/nvim/lua/config/options.lua` и действующая сессия Hyprland.
