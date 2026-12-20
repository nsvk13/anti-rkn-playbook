# Не работает: что смотреть

Иди сверху вниз и не перескакивай шаги.

## 1. Сервис на VPS жив

```sh
ansible vps1 -m shell -a 'systemctl is-active vless hysteria-server; ss -ltnup | grep 443'
```

Ожидается `active`, TCP 443 у `sing-box`, UDP 443 у `hysteria`. Логи:

```sh
ansible vps1 -m shell -a 'journalctl -u vless -u hysteria-server -n 30 --no-pager'
```

## 2. Сервер работает сам по себе

Запусти клиент прямо на VPS и сходи через него наружу. Если отсюда не работает, проблема
в сервере или в конфиге, а не в сети.

## 3. Пакеты доходят

Самый полезный тест. Сними трафик одновременно на клиенте (или роутере) и на VPS и сравни,
сколько отправлено и сколько дошло.

На VPS (`<CLIENT_IP>` — публичный IP клиента, его покажет `curl ifconfig.me`):

```sh
timeout 30 tcpdump -ni eth0 -w /root/v.pcap "host <CLIENT_IP>"
```

На роутере:

```sh
tcpdump -ni pppoe-wan -w /tmp/r.pcap "host <VPS_IP>"
```

Во время записи подёргай прокси. Потом сравни счётчики в обе стороны.

| Что видно | Что это значит |
|-----------|----------------|
| До VPS не доходит ничего | фаервол хостера или блок по IP |
| Первые 10-15 пакетов проходят, потом тишина в обе стороны, хотя клиент продолжает слать | DPI глушит поток. Для UDP это частая история, порт не спасает. Переходи на VLESS + Reality |
| Большие пакеты теряются, маленькие проходят | MTU. Проверь `ip link` на WAN, у PPPoE обычно 1480-1492 |
| Всё доходит, а клиент ругается | смотри ошибку клиента ниже |

## 4. Ошибки клиентов

| Ошибка | Причина |
|--------|---------|
| `reality verification failed` (sing-box, Forkop, Hiddify) | неверный `pbk`/`sid` в ссылке или сервер на свежем Xray-core. Роль ставит sing-box, с ней такого быть не должно |
| `manual Hysteria2 proxy link is invalid` (Forkop 1.0.x) | диапазон портов в ссылке. Бери `uri_single_port` |
| `no enabled sections` (Forkop) | секция выключена |
| `sendto: message too long` (hysteria) | MTU на твоей стороне меньше ~1300, часто из-за WireGuard или другого туннеля поверх |
| `Permission denied (publickey,password)` (ansible) | ключ не закинут: `ssh-copy-id root@<VPS_IP>` |

## 5. Сайт-маска для Reality

`vless_reality_target` должен отвечать по TLS 1.3 и HTTP/2 с VPS и не быть заблокирован
у клиента:

```sh
curl -sI --tlsv1.3 --http2 https://www.nvidia.com/ -o /dev/null -w '%{http_version}\n'
```

Не бери `www.microsoft.com` и `www.apple.com`: Xray сам предупреждает, что под них
маскируются все, и такие сервера чаще попадают под блок.
