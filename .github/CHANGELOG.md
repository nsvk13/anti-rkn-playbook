# Changelog

Формат: [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/), версии по [semver](https://semver.org/lang/ru/).

## [Unreleased]

## [0.1.0] - 2026-12-20

### Added

- Роль `vless`: VLESS + XTLS Vision + Reality на sing-box. UUID, ключи и short_id
  генерируются на сервере, ссылка `vless://` в конце деплоя.
- Роль `hysteria2`: Hysteria2 с salamander, port hopping через nftables, TLS через
  самоподписанный сертификат с пином, ACME или свои файлы. Две ссылки: с port hopping
  и с одним портом.
- Открытие портов в ufw/firewalld, если они активны.
- `Makefile`: `init`, `deploy-*`, `*-uri`, `destroy-*`, работа с vault.
- Раздельный инвентарь: `inventory/example/` в репо, `inventory/local/` в `.gitignore`.
- `flake.nix` с окружением для разработки.
- CI: yamllint, ansible-lint, syntax-check, `nix flake check`. Релиз по тегу.
- Документация: OpenWrt (Forkop/Podkop), траблшутинг.

[Unreleased]: https://github.com/nsvk13/anti-rkn-playbook/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/nsvk13/anti-rkn-playbook/releases/tag/v0.1.0
