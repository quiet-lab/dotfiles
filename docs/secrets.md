# Секреты в chezmoi: шифрование age

Ключи API, пароли и токены в источник chezmoi открытым текстом не попадают:
файл с секретом хранится в git зашифрованным и расшифровывается в `$HOME`
при `chezmoi apply`. Выбор — запись
[`decisions/0012-secrets-age.md`](decisions/0012-secrets-age.md).

## Из чего состоит

**`~/.config/chezmoi/chezmoi.toml`** — конфигурация chezmoi этой машины:
`encryption = "age"`, путь к паре ключей и получатель шифрования. Файл лежит
только в `$HOME`, chezmoi его не создаёт и в git не кладёт (см.
[`host-state.md`](host-state.md), «Секреты: конфигурация chezmoi и пара
ключей age»).

**`~/.config/chezmoi/key.txt`** — пара ключей age, права `0600`. Без неё
файлы с префиксом `encrypted_` не расшифровать, поэтому копия пары хранится
вне репозитория: при переустановке её переносят на новую машину **до**
первого `chezmoi apply`. Потеря пары означает, что секреты придётся выпустить
заново (ключ API — перевыпустить в кабинете сервиса), сам репозиторий при
этом остаётся целым.

**Файл секрета в источнике** называется `encrypted_<имя>.age`; закрытый
каталог chezmoi помечает префиксом `private_`. Из имени
`dot_config/private_secrets/encrypted_private_dashscope.env.age` получается
`~/.config/secrets/dashscope.env` с правами `0600`.

## Какие секреты есть

| Файл в `$HOME` | Источник в репозитории | Кто читает |
| --- | --- | --- |
| `~/.config/secrets/dashscope.env` | `dot_config/private_secrets/encrypted_private_dashscope.env.age` | `~/.bashrc` (шаблон `dot_bashrc.tmpl`) подключает его при старте оболочки |

## Добавить секрет

```bash
umask 077
mkdir -p ~/.config/secrets
printf "export SOME_TOKEN='значение'\n" > ~/.config/secrets/some-token.env
chmod 600 ~/.config/secrets/some-token.env
chezmoi add --encrypt ~/.config/secrets/some-token.env
```

Затем в шаблоне, которому нужен секрет, — подключение файла:

```bash
if [ -r ~/.config/secrets/some-token.env ]; then
  . ~/.config/secrets/some-token.env
fi
```

`chezmoi apply` создаст файл в `$HOME` из зашифрованного источника.

## Изменить секрет

Правится файл в `$HOME`, затем значение забирается в источник и там
шифруется заново:

```bash
chezmoi re-add ~/.config/secrets/dashscope.env   # $HOME → источник, шифрует
chezmoi cat ~/.config/secrets/dashscope.env      # что лежит в источнике
chezmoi status                                   # расхождений нет
```

Секрет не обязан быть переменной оболочки: так же хранятся любые файлы
с учётными данными, которые программа читает с диска.

## Проверка

```bash
chezmoi cat ~/.config/secrets/dashscope.env | sed 's/=.*/=…/'   # ключи на месте, значения скрыты
git -C ~/.local/share/chezmoi grep -n 'sk-ws' ; echo "rc=$?"     # rc=1 — открытого ключа в источнике нет
bash -ic 'test -n "$DASHSCOPE_API_KEY" && echo ключ в оболочке'    # ключ доходит до новой оболочки
chezmoi verify                                                   # $HOME совпадает с источником
```

## Если chezmoi не расшифровывает

Признак — ошибка `chezmoi apply` на файле с `.age` и сообщение о том, что
не найдена пара ключей. Тогда проверяется `~/.config/chezmoi/key.txt`
и строка `identity` в `chezmoi.toml`: у `key.txt` права `0600`, путь
совпадает. Выдумывать новую пару нельзя — файлы в репозитории зашифрованы
на старую, их придётся шифровать заново уже новым ключом.