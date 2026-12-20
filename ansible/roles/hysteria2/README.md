# hysteria2

Ставит сервер [Hysteria2](https://github.com/HyNetworks/hysteria) из релизов GitHub
(бинарь сверяется с `hashes.txt`), запускает `hysteria-server.service` от пользователя
`hysteria` и в конце печатает клиентскую ссылку `hysteria2://`.

## Структура

- `tasks/prepare.yml` — проверка переменных, пакеты, пользователь, каталоги, sysctl
- `tasks/setup.yml` — скачивание бинаря нужной версии с проверкой sha256
- `tasks/firewall.yml` — порты в ufw/firewalld, port hopping через nftables
- `tasks/configure.yml` — сертификат, `config.yaml`, systemd-юнит, клиентская ссылка
- `tasks/destroy.yml` — полное удаление (`hysteria2_state: absent`)

## Быстрый старт

```sh
make deps          # коллекции ansible.posix и community.general
make init          # inventory/local/ из inventory/example/ + .vault_pass + зашифрованные секреты
# вписать хост в inventory/local/hosts.yml (группа hysteria2)
make ping
make deploy-hysteria          # в конце печатается ссылка hysteria2://
make hysteria-uri HOST=vps1   # вывести ссылку ещё раз
```

`inventory/local/` и `.vault_pass` в гит не попадают: сохрани его в менеджер паролей, без него секреты не расшифровать.

## TLS

- `self_signed` (по умолчанию) — сертификат генерируется на хосте, в ссылку
  добавляются `insecure=1` и `pinSHA256`, так что MITM не пройдёт.
- `acme` — нужен домен, указывающий на хост; роль откроет TCP 80/443 для челленджа.
- `files` — свои сертификат и ключ, уже лежащие на хосте (читаемы пользователем `hysteria`).

## Фаервол и port hopping

- Если на хосте активен ufw или firewalld, роль открывает в нём UDP `hysteria2_listen_port`
  (и TCP 80/443 для ACME). Сами фаерволы роль не включает и SSH не трогает.
- Port hopping: таблица `inet hysteria2` в nftables перенаправляет UDP
  `hysteria2_port_hopping_start`-`hysteria2_port_hopping_end` на listen-порт. DNAT
  срабатывает до фильтрации, поэтому в фаерволе достаточно listen-порта.
  Правила поднимает юнит `hysteria2-port-hopping.service`, переживает рестарт `nftables.service`.
- Security group / фаервол в панели хостера роль не видит: там UDP-диапазон открывать руками.
