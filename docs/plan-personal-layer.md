# План: личный слой и синхронизация настроек

Дата: 2026-12-03
Статус: согласовано направление — отдельный приватный оверлей-репозиторий.
Часть работы выполнена 2026-12-04: рабочие алиасы удалены из ядра.
Цель: публичный `bash-sync` остаётся чистым ядром для GitHub, личные алиасы и рабочие
настройки синхронизируются между машинами через приватный Git-репозиторий.

## 1. Проблема

В публичных модулях остаётся рабочая специфика:

- `.bashrc` — `ANDROID_HOME`, JetBrains, nvm;
- `config/git.sh` — дефолтные имя/email.

Рабочие алиасы (`osmohub`, `stroybase`, `mob*`, Laravel/docker-команды) и проектные
функции путей (`marketplace_path`, `osmohub_path`, `tsus_mobile_path`) уже удалены
из ядра; при необходимости их можно восстановить из истории Git и перенести
в приватный оверлей.

Из-за оставшейся специфики репозиторий нельзя полностью использовать как шаблон: чужому
пользователю не нужны ваши проекты, а вам нужно синхронизировать их между машинами.
`~/.bashrc_local` не подходит для синхронизации, потому что он машинно-специфичен
(`PROJECTS_ROOT`, токены, локальные пути).

## 2. Решение: три слоя

| Слой | Где | В Git | Синхронизация | Что хранит |
|---|---|---|---|---|
| Ядро | `~/.bash-sync` (из `config/`) | публичный `bash-sync` | `install/update` | универсальные модули, алиасы, пути |
| Личный слой | `~/.bash-sync-user` | приватный `bash-sync-user` | `git pull` | рабочие проекты, личные алиасы, prompt |
| Машинный слой | `~/.bashrc_local` | нет | вручную/бэкап | `PROJECTS_ROOT`, токены, локальные пути |

Секреты (токены, пароли, private keys) не должны попадать даже в приватный репозиторий:
только `~/.bashrc_local` или внешний secret manager (`pass`, `op`, env).

## 3. Целевая структура

### Публичный репозиторий

```text
config/
├── main.sh          # загрузчик ядра
├── config.sh
├── colors.sh
├── logo.sh
├── messages.sh
├── helpers.sh
├── paths.sh         # только универсальные пути
├── prompt.sh        # настройка prompt (config/prompt.sh)
├── git.sh           # универсальные git-настройки
├── aliases.sh       # только универсальные алиасы
└── os/
examples/
└── user-overlay/
    ├── README.md
    ├── main.sh
    ├── aliases.sh
    ├── paths.sh
    └── prompt.sh
```

`examples/user-overlay/` — шаблоны без реальных названий проектов. Они показывают, как
сделать личный слой, но не подключаются автоматически.

### Приватный репозиторий `bash-sync-user`

```text
main.sh          # подключает модули ниже
aliases.sh       # рабочие и личные алиасы
paths.sh         # функции путей рабочих проектов
prompt.sh        # опционально: переопределение prompt_build/CFG_PROMPT_*
git.sh           # опционально: личные git-настройки
README.md        # что это и как обновлять
```

Клонируется в `~/.bash-sync-user` и подключается **напрямую**, без копирования.
Один источник правды.

## 4. Изменения в загрузчике

В `config/main.sh` после `aliases.sh`, но до `.bashrc_local`:

```bash
# Phase 6: личный оверлей (опционально, отдельный приватный репозиторий)
BASH_SYNC_USER_DIR="${BASH_SYNC_USER_DIR:-$HOME/.bash-sync-user}"
if [[ -f "$BASH_SYNC_USER_DIR/main.sh" && -r "$BASH_SYNC_USER_DIR/main.sh" ]]; then
    _log "INFO" "Loading user overlay from $BASH_SYNC_USER_DIR"
    # shellcheck source=/dev/null
    source "$BASH_SYNC_USER_DIR/main.sh"
    _log "LOADED" "user-overlay"
fi
```

Почему после `aliases.sh`:

- личный слой должен переопределять универсальные алиасы;
- `.bashrc_local` остаётся последним и переопределяет всё машинное;
- функции путей и `cd_safe` уже загружены, поэтому оверлей может ими пользоваться;
- `prompt_build` из оверлея будет вызван позже из `.bashrc`, поэтому переопределение
  сработает.

`BASH_SYNC_USER_DIR` нужен для тестов и нестандартных установок.

## 5. Что вынести из ядра

### `config/paths.sh`

Оставить:

```bash
work_root() { echo "${PROJECTS_ROOT:-$HOME/Projects}"; }
exercises_root() { echo "$(work_root)/_EX"; }
learning_root() { exercises_root; }
```

Уже удалено из ядра (2026-12-04):

```bash
marketplace_path() { echo "$(work_root)/stroybase"; }
osmohub_path() { echo "$(marketplace_path)/apps/osmohub"; }
tsus_mobile_path() { echo "$(work_root)/mptsus"; }
```

При создании приватного оверлея эти функции можно восстановить из истории Git
(`git log -S marketplace_path -- config/paths.sh`) и перенести в `paths.sh` оверлея.

### `config/aliases.sh`

Оставить универсальное:

- bash: `c`, `..`, `...`, `pro`, `proex`, `bshr`, `bshtest`, `edit-config`;
- git: `a`, `gcom`, `agcom`, `gf`, `gs`, `gl`, `gp`, `gpl`, `gck`, `gsw`, `gb` и т.п.;
- node/npm/vite — если считаем универсальными;
- docker: `docker-up`, `docker-down`, `docker-restart` — если оставляем.

Уже удалено из ядра (2026-12-04):

- `osmohub`, `stroybase`, `gckam`, `gckdev`, `osmostart`, `osmorun`, `osmoser`,
  `osmobook`, `osmoswag`, `osmoseed`;
- `mob`, `mcls`, `mobcls`, `mobs`, `mobupd`;
- `docker-migrate`, `composer-install`, `migrate-fresh`, `docker-stop`.

При создании приватного репозитория эти алиасы нужно восстановить из истории Git
(`git show d70f386:config/aliases.sh`) и перенести в `bash-sync-user/aliases.sh`.

### `config/git.sh`

Оставить:

- `GIT_PAGER`, `GIT_EDITOR`;
- git completion;
- fallback `__git_ps1`.

Перенести в шаблон/оверлей:

- `GIT_USER_NAME`, `GIT_USER_EMAIL` — это личные данные, а не настройки ядра.

### `.bashrc`

`ANDROID_HOME`, JetBrains, nvm — либо в `config/tools.sh` с проверками существования,
либо в личный оверлей. Для публичного ядра лучше `config/tools.sh`, потому что nvm/Android
встречаются у многих, но должны проверяться через `[ -d ... ]`.

## 6. Изменения в скриптах

### `scripts/install.sh`

Добавить опцию:

```bash
--user-repo <git-url>   # клонировать личный оверлей в ~/.bash-sync-user
```

или поддержать переменную `BASH_SYNC_USER_REPO`. Если оверлея нет — просто напечатать
подсказку, установка не должна падать.

Не копировать оверлей в `~/.bash-sync`: он живёт отдельно и подключается напрямую.

### `scripts/update.sh`

Добавить обновление оверлея:

```bash
if [ -d "$BASH_SYNC_USER_DIR/.git" ]; then
    git -C "$BASH_SYNC_USER_DIR" pull --ff-only || \
        echo "Warning: не удалось обновить $BASH_SYNC_USER_DIR"
fi
```

Порядок: сначала ядро, потом оверлей. Если оверлей не git-репозиторий — пропустить.

### `scripts/uninstall.sh`

Личный оверлей **не удалять**: это данные пользователя, возможно, с несохранёнными
коммитами. Достаточно напечатать путь и напомнить, что он остался.

### `config/helpers.sh`

Добавить команды редактирования по слоям:

```bash
edit-config  # ~/.bashrc_local (машинное)
edit-user    # ~/.bash-sync-user (личное, синхронизируется)
edit-core    # ~/.bash-sync (ядро)
```

`edit-config` сохраняет текущее поведение (редактирует `.bashrc_local`).

## 7. Публичный репозиторий: примеры и документация

В `examples/user-overlay/` положить:

- `main.sh` — как подключать модули;
- `aliases.sh` — примеры с плейсхолдерами (`myproject`, `work`), без реальных названий;
- `paths.sh` — примеры функций от `PROJECTS_ROOT`;
- `prompt.sh` — пример переопределения prompt;
- `README.md` — как создать приватный репозиторий и подключить его.

В README добавить раздел «Личный слой»:

1. Зачем нужен.
2. Как создать приватный репозиторий.
3. Как клонировать в `~/.bash-sync-user`.
4. Что синхронизируется, а что остаётся в `.bashrc_local`.
5. Политика секретов.

## 8. Миграция текущей машины

1. Создать приватный репозиторий `bash-sync-user` на GitHub/GitLab.
2. Клонировать в `~/.bash-sync-user`.
3. Перенести в него:
   - рабочие и личные алиасы и функции путей (восстановить из истории Git, если нужно);
   - при необходимости `GIT_USER_NAME`/`GIT_USER_EMAIL`;
   - настройки prompt.
4. Удалить из `config/` оставшуюся специфику (алиасы и пути уже удалены, `.bashrc` — ещё нет).
5. Оставить в `~/.bashrc_local` только `PROJECTS_ROOT`, токены и машинные особенности.
6. Запустить `scripts/update.sh` на каждой машине.
7. Проверить: `paths`, `bshtest`, рабочие алиасы, prompt.

## 9. Тесты

Добавить в `tests/`:

- `user-overlay.bats`:
  - при отсутствии `~/.bash-sync-user` конфиг грузится без ошибок;
  - при наличии оверлея его алиасы доступны;
  - оверлей переопределяет алиас ядра;
  - `.bashrc_local` переопределяет оверлей;
  - `BASH_SYNC_USER_DIR` переопределяет путь.
- `install.bats`:
  - `--user-repo` клонирует оверлей в тестовый HOME;
  - без `--user-repo` установка проходит.
- `update.bats`:
  - оверлей с `.git` обновляется;
  - без `.git` — предупреждение, но не падение.
- `uninstall.bats`:
  - оверлей остаётся на месте.

## 10. Порядок работ

1. Добавить загрузку `BASH_SYNC_USER_DIR` и тесты (без переноса алиасов — только каркас).
2. Создать `examples/user-overlay/` и документацию.
3. Перенести work-специфику из `.bashrc` (алиасы и пути уже удалены).
4. Добавить `--user-repo`, обновление и защиту в скриптах.
5. Обновить README/AGENTS.
6. Проверить на двух машинах: Linux и Windows Git Bash (или macOS).

## 11. Открытые вопросы

- Название переменной: `BASH_SYNC_USER_DIR` или `BASH_SYNC_PRIVATE_DIR`.
- Нужен ли `install.sh --user-repo` или достаточно документации.
- Оставлять ли универсальные docker-алиасы в ядре.
- Нужен ли отдельный `edit-user` или достаточно `edit-config` с выбором.
- Хранить ли в оверлее `GIT_USER_*` или только в `.bashrc_local`.
