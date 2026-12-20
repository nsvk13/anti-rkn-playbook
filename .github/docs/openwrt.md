# OpenWrt: Forkop и Podkop

[Forkop](https://github.com/ushan0v/forkop) и [Podkop](https://github.com/itdoginfo/podkop)
пускают через прокси только заблокированные сайты, остальное идёт напрямую. Внутри у обоих
sing-box, поэтому они понимают обычные ссылки `vless://` и `hysteria2://`.

## Добавить сервер

1. Службы → Forkop → **Секции**.
2. Открой секцию или нажми **Добавить**.
3. На вкладке **Маршрут** вставь ссылку в **URI подключения**. **Действие** — Connection.
4. Проверь, что секция **включена**. Выключенная секция молча превращает Forkop в
   «всё напрямую», а в логе будет `no enabled sections`.
5. **Сохранить** → **Сохранить и применить**.
6. **Статус** → **Запустить диагностику**, всё должно быть зелёным.

SSH для этого не нужен. Он понадобится только для установки самого Forkop.

## Какую ссылку брать

| Что стоит на роутере | VLESS + Reality | Hysteria2 |
|----------------------|-----------------|-----------|
| Forkop 2.x | `vless-uri` | `uri` (с port hopping) |
| Forkop 1.0.x | `vless-uri` | только `uri_single_port`: диапазон портов он считает ошибкой (`manual Hysteria2 proxy link is invalid`) |

Версию видно в LuCI или по SSH: `opkg list-installed | grep forkop`.

## Сервер на sing-box, а не на Xray

Роль `vless` ставит на сервер sing-box. Xray-core 26.10.21 и 26.11.9 отклоняют
Reality-рукопожатие от клиентов на sing-box, то есть от Forkop, Podkop и Hiddify.
В логе клиента это выглядит как `reality verification failed`, в логе Xray — как
`authentication failed or validation criteria not met`. Сервер на sing-box принимает
и sing-box, и Xray-клиентов.

## Пин сертификата в hysteria2

Forkop выкидывает из ссылки `pinSHA256` и оставляет `insecure=1`, то есть сертификат на
роутере не проверяется. Подменить сервер всё равно не выйдет: без пароля salamander
посредник не сможет даже начать рукопожатие. Пароль лежит в той же ссылке, поэтому если
утечёт ссылка, утечёт всё сразу. Береги ссылку.

## Как менять конфиг роутера и не остаться без интернета

Если правишь Forkop по SSH, перед изменением поставь таймер отката:

```sh
cp /etc/config/forkop /root/forkop.bak
( sleep 180; [ -f /tmp/forkop-keep ] || { cp /root/forkop.bak /etc/config/forkop; /etc/init.d/forkop restart; } ) &
# меняешь конфиг, перезапускаешь, проверяешь
touch /tmp/forkop-keep   # всё работает, отменяем откат
```

Если Forkop не стартует, он сам откатывает DNS и пускает трафик напрямую. Обычные сайты
при этом работают, перестают открываться только заблокированные.

## Проверить прокси с роутера

У каждой секции Forkop есть mixed-инбаунд на роутере, адрес и порт видны в
`/etc/sing-box/config.json`. Через него можно гонять curl:

```sh
curl -x socks5h://192.168.1.1:2080 https://ifconfig.me   # должен вернуть IP VPS
```
