# anti-rkn-playbook

Ansible-роли, чтобы поднять свой прокси на VPS одной командой и не возиться руками.
Ставят сервер, открывают порты, генерируют секреты и в конце печатают готовую ссылку для
клиента.

| Роль | Протокол | Транспорт | Статус |
|------|----------|-----------|--------|
| [`vless`](ansible/roles/vless/) | VLESS + Reality (sing-box) | TCP 443 | работает |
| [`hysteria2`](ansible/roles/hysteria2/) | Hysteria2 + salamander, port hopping | UDP 443, 20000-50000 | работает, но UDP режут не везде одинаково |
| `amneziawg3` | AmneziaWG | UDP | в планах |

Что выбрать: начинай с **VLESS + Reality**. Он идёт по TCP и для DPI выглядит как обычный
HTTPS к большому сайту. Hysteria2 быстрее, но у многих провайдеров ТСПУ глушит UDP-потоки
к зарубежным хостингам: соединение устанавливается и через долю секунды умирает. Ставь обе
роли на один сервер, они не мешают друг другу, а дальше смотри, что у тебя проходит.

## Что нужно

- VPS с Ubuntu или Debian (проверено на Ubuntu 26.04, x86_64 и arm64) и root-доступ по SSH-ключу.
- На своей машине: Nix **или** Python 3.12+.

## Быстрый старт

### 1. Окружение

С Nix (всё нужное приедет само):

```sh
nix develop          # или direnv allow, .envrc уже лежит в репо
```

Без Nix:

```sh
python3 -m venv .venv && . .venv/bin/activate
pip install -r ansible/requirements.txt
cd ansible && make deps
```

Дальше все команды запускаются из каталога `ansible/`.

### 2. Инвентарь и секреты

```sh
make init
```

Команда создаёт `inventory/local/` из `inventory/example/` и генерирует пароли для hysteria2
в зашифрованном `vault.yml`. Ключ от vault кладётся в `.vault_pass`.

- `inventory/local/` и `.vault_pass` в гит не попадают, твой IP никуда не утечёт.
- **Сохрани `.vault_pass` в менеджер паролей.** Без него секреты не расшифровать.

Впиши свой сервер в `inventory/local/hosts.yml`:

```yaml
all:
  children:
    vless:
      hosts:
        vps1:
          ansible_host: 203.0.113.10
          ansible_user: root
    hysteria2:
      hosts:
        vps1:
          ansible_host: 203.0.113.10
          ansible_user: root
```

Проверь доступ:

```sh
make ping
```

Если `Permission denied`, закинь ключ на сервер: `ssh-copy-id root@203.0.113.10`.

### 3. Деплой

```sh
make deploy-vless
make deploy-hysteria
```

В конце деплоя в выводе будет ссылка `vless://` или `hysteria2://`. Получить её ещё раз:

```sh
make vless-uri
make hysteria-uri
```

У hysteria2 две ссылки: `uri` с port hopping и `uri_single_port` для клиентов, которые
диапазон портов не понимают (например, Forkop 1.0.x).

Ссылка — это полный доступ к серверу. Не кидай её в чаты, issue и логи CI.

### 4. Клиенты

Ссылку понимают Hiddify, v2rayN, NekoBox, Streisand, Happ и роутеры с sing-box.
Настройка роутера на OpenWrt через Forkop/Podkop: [.github/docs/openwrt.md](.github/docs/openwrt.md).

## Команды

`make help` в каталоге `ansible/` покажет всё. Основное:

| Команда | Что делает |
|---------|------------|
| `make init` | создать `inventory/local/` и секреты |
| `make ping` | проверить SSH до серверов |
| `make deploy-vless` / `make deploy-hysteria` | поставить или обновить |
| `make vless-uri` / `make hysteria-uri` | показать клиентскую ссылку |
| `make destroy-vless CONFIRM=yes` | снести с сервера |
| `make vault-edit` | поправить секреты |
| `make check` | синтаксис и ansible-lint |

`HOST=vps1` ограничит команду одним сервером, `ARGS='-v'` передаст аргументы в `ansible-playbook`.

## Что роли делают с сервером

- Качают бинарь с GitHub и сверяют sha256. Не сошлось — деплой падает.
- Запускают сервис от отдельного пользователя, без root, с ограничениями systemd.
- Если активен ufw или firewalld, открывают в нём нужные порты. Сами фаерволы не включают
  и SSH не трогают.
- hysteria2 добавляет свою таблицу nftables для port hopping. Чужие правила не трогает.
- Повторный запуск ничего не меняет (`changed=0`), если не менялись переменные.

Фаервол в панели хостера (security group) роли не видят, его открываешь сам:
TCP 443 для VLESS, UDP 443 и 20000-50000 для hysteria2.

## Не работает

Разбор типовых проблем и как понять, кто режет трафик:
[.github/docs/troubleshooting.md](.github/docs/troubleshooting.md).

## Структура

```
ansible/
  Makefile               все команды
  playbooks/             по плейбуку на роль
  roles/<роль>/          prepare → setup → configure, destroy для удаления
  inventory/example/     пример инвентаря, лежит в репо
  inventory/local/       твой инвентарь, в .gitignore
.github/
  docs/                  OpenWrt, траблшутинг
  workflows/             проверка и релизы
flake.nix                окружение для nix develop
```

## Участие

Как устроены роли и как прислать PR: [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md).
Нашёл дыру в безопасности — не пиши в issue, см. [.github/SECURITY.md](.github/SECURITY.md).

## Лицензия

[MIT](LICENSE).
