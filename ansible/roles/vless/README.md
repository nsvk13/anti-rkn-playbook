# vless

Ставит [sing-box](https://github.com/SagerNet/sing-box) (архив сверяется с sha256 из релиза GitHub) и поднимает
VLESS + XTLS Vision + Reality на TCP. В конце печатает клиентскую ссылку `vless://`.

Секретов в инвентаре нет: UUID, ключ Reality и short_id генерируются на хосте при первом
запуске и лежат в `/etc/vless/secrets.json`. Повторные прогоны их не меняют.

## Структура

- `tasks/prepare.yml` — проверка переменных, пакеты, пользователь, каталоги
- `tasks/setup.yml` — скачивание sing-box нужной версии с проверкой sha256
- `tasks/secrets.yml` — генерация и чтение UUID, ключей Reality, short_id
- `tasks/firewall.yml` — порт в ufw/firewalld, если они активны
- `tasks/configure.yml` — `config.json` (проверяется `sing-box check`), systemd-юнит, ссылка
- `tasks/destroy.yml` — полное удаление (`vless_state: absent`)

## Использование

```sh
make deploy-vless
make vless-uri HOST=vps1
```

## Reality target

`vless_reality_target` — чужой сайт, под который маскируется сервер. Он должен отвечать
по TLS 1.3 и h2 с VPS и не быть заблокирован у клиентов. Проверить с VPS:

```sh
curl -sI --tlsv1.3 --http2 https://www.nvidia.com/ -o /dev/null -w '%{http_version}\n'
```

## Почему sing-box, а не Xray

Xray-core 26.10.21 и 26.11.9 отклоняют Reality-рукопожатие клиентов на sing-box
(`authentication failed or validation criteria not met`), а под эту категорию попадают
Forkop/Podkop на OpenWrt и Hiddify. Xray 26.3.27 их ещё пускал, но в 26.10.21 вошёл фикс
безопасности, поэтому пинить старую версию не стоит. Сервер на sing-box принимает и
клиентов на sing-box, и клиентов на Xray.

## Совместимость с hysteria2

Можно ставить на один хост: VLESS слушает TCP 443, hysteria2 — UDP 443.
