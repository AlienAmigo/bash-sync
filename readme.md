<p align="left">
  <img src="assets/logo.svg" alt="BASH SYNC — Bash Configuration Manager">
</p>

# Bash Configuration Manager

[![Lint & Test](https://github.com/AlienAmigo/bash-sync/actions/workflows/lint.yml/badge.svg)](https://github.com/AlienAmigo/bash-sync/actions/workflows/lint.yml)

Модульная система конфигурации для bash, обеспечивающая синхронизацию настроек между разными компьютерами через Git.

## 📁 Структура проекта

```
.
├── .bashrc                    # Основной файл конфигурации bash
├── config/                    # Модульная конфигурация
│   ├── main.sh               # Главный загрузчик
│   ├── config.sh             # Флаги конфигурации
│   ├── paths.sh              # Пути к проектам и директориям
│   ├── messages.sh           # Сообщения и тексты
│   ├── colors.sh             # Цветовые переменные
│   ├── logo.sh               # Приветственный ASCII-логотип
│   ├── helpers.sh            # Вспомогательные функции
│   ├── aliases.sh            # Алиасы команд
│   ├── git.sh                # Git настройки
│   ├── prompt.sh             # Сборка PS1 из CFG_PROMPT_*
│   └── os/                   # OS-specific конфигурации
│       ├── windows.sh
│       ├── linux.sh
│       └── macos.sh
├── assets/
│   └── logo.svg               # Логотип для readme (те же цвета, что в терминале)
├── docs/
│   ├── roadmap.md             # План исправлений и развития
│   ├── plan-migrate-config-dir.md  # План миграции ~/config -> ~/.bash-sync
│   ├── plan-personal-layer.md      # План личного слоя и синхронизации
│   ├── plan-prompt-config.md       # План настраиваемого prompt
│   ├── review-code-and-plans.md    # Ревью кода и выполненных планов
│   └── review-documentation.md     # Аудит актуальности документации
├── scripts/                   # Скрипты управления
│   ├── install.sh            # Установка
│   ├── update.sh             # Обновление
│   ├── uninstall.sh          # Удаление
│   ├── dev-setup.sh          # Установка инструментов разработки
│   └── lib-config-dir.sh     # Общая логика путей и миграции ~/config -> ~/.bash-sync
├── tests/                     # Тесты конфигурации
│   ├── test_helper.bash      # Общие функции bats (изолированное тестовое окружение)
│   ├── install.bats          # Bats-тесты install.sh
│   ├── update.bats           # Bats-тесты update.sh
│   ├── uninstall.bats        # Bats-тесты uninstall.sh
│   ├── helpers.bats          # Bats-тесты helpers.sh
│   ├── aliases.bats          # Bats-тесты алиасов
│   ├── paths.bats            # Bats-тесты paths.sh
│   ├── bashrc.bats           # Bats-тесты загрузчика .bashrc
│   ├── migrate.bats          # Bats-тесты миграции ~/config -> ~/.bash-sync
│   └── smoke.sh              # Smoke-тест загрузки конфигурации
├── .github/workflows/         # CI: линт и тесты (GitHub Actions)
├── .editorconfig              # Настройки форматирования (shfmt)
├── .gitattributes             # Принудительный LF для текстовых файлов
├── .pre-commit-config.yaml    # Git-хуки: линт и форматирование до коммита
├── .gitignore
├── AGENTS.md                  # Правила разработки для AI-агентов
├── LICENSE                    # MIT License
└── readme.md                  # Эта документация
```

Локальные настройки `~/.bashrc_local` живут в домашней директории и в репозиторий не входят (см. раздел «Кастомизация»).

При установке (`scripts/install.sh`) содержимое `config/` копируется в `~/.bash-sync` — оттуда конфигурация и загружается. Путь можно переопределить переменной окружения `BASH_SYNC_DIR` (нестандартные установки, тесты).

## 🚀 Быстрый старт

### Установка на новом компьютере

1. **Клонируйте репозиторий:**

```bash
git clone <ваш-репозиторий> ~/bash-sync
cd ~/bash-sync
```

2. **Запустите установку:**

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

3. **Настройте локальные параметры:**

```bash
nano ~/.bashrc_local
# Отредактируйте:
# export PROJECTS_ROOT="/ваш/путь/к/проектам"
# export GIT_USER_NAME="Ваше Имя"
# export GIT_USER_EMAIL="ваш@email.com"
```

4. **Примените изменения:**

```bash
source ~/.bashrc
```

## 🔧 Модульная система

### Порядок загрузки модулей

Модули загружаются в следующем порядке:

1. **Базовые настройки** (.bashrc) - история, shell опции
2. **Основные модули**:
   - `config.sh` - флаги конфигурации
   - `colors.sh` - цветовые переменные
   - `logo.sh` - приветственный ASCII-логотип
   - `messages.sh` - тексты сообщений
   - `helpers.sh` - вспомогательные функции
   - `paths.sh` - пути к проектам
3. **OS-specific модули** (автоматически определяется ОС)
4. **Git конфигурация**
5. **Prompt** (`prompt.sh`, использует `__git_ps1` и `CL_*`)
6. **Алиасы команд**

### Основные модули

#### `config.sh`

Управляющие флаги:

```bash
export CFG_IS_LOG_ON=true      # Логирование действий
export CFG_SHOW_LOGO=true      # ASCII-логотип при старте (false — отключить)
```

#### `logo.sh`

Приветственный ASCII-логотип в стиле Matrix при старте интерактивной сессии: буквы из символов с вертикальным градиентом зелёного и редкими белыми «головами дождя».

- Управляется флагом `CFG_SHOW_LOGO` (по умолчанию включен)
- Быстрое отключение на машине: `export CFG_SHOW_LOGO=false` в `.bashrc_local`
- Показать в любой момент: `logo`
- Требует UTF-8 терминал (Linux, macOS, Windows Terminal, Git Bash)

#### `paths.sh`

Пути вычисляются **функциями** от `PROJECTS_ROOT` (позднее связывание). Благодаря этому переопределение `PROJECTS_ROOT` в `.bashrc_local` подхватывается автоматически — алиасы `pro`, `stroybase`, `osmohub`, `mob` всегда ведут в актуальную директорию:

```bash
work_root          # $PROJECTS_ROOT
exercises_root     # $PROJECTS_ROOT/_EX
marketplace_path   # $PROJECTS_ROOT/stroybase
osmohub_path       # $PROJECTS_ROOT/stroybase/apps/osmohub
# и другие...
```

При необходимости в `.bashrc_local` можно переопределить и сами функции (`marketplace_path()` и т.д.).

Переопределение в `.bashrc_local`:

```bash
export PROJECTS_ROOT="/ваш/путь/к/проектам"
```

#### `aliases.sh`

Алиасы для:

- Bash (`c`, `..`, `...`)
- Git (`gs`, `gp`, `gck`, и т.д.)
- Node.js (`i`, `s`, `dv`)
- Docker (`docker-up`, `docker-down`)
- Проектные команды (`osmohub`, `stroybase`)

#### `helpers.sh`

Вспомогательные функции:

- `cd_safe()` - безопасный переход в директорию
- `paths()` - показывает текущие пути
- `reload()` - перезагружает конфигурацию
- `edit-config()` - редактирует конфигурацию

#### `prompt.sh`

Собирает `PS1` из переменных `CFG_PROMPT_*`; по умолчанию вид не меняется.
Подробности и примеры — в разделе «Настройка prompt».

## ⚙️ Кастомизация

### Локальные настройки (.bashrc_local)

Файл `~/.bashrc_local` НЕ синхронизируется через Git и предназначен для настроек конкретной машины:

```bash
# Пути к проектам (переопределяют paths.sh)
export PROJECTS_ROOT="$HOME/Projects"          # Linux/Mac
# или
export PROJECTS_ROOT="/c/Users/User/Projects"  # Windows

# Git-идентификация (используется конфигом для проверки и как значения
# по умолчанию; сами git-настройки задайте отдельно:
# git config --global user.name / user.email)
export GIT_USER_NAME="Ваше Имя"
export GIT_USER_EMAIL="ваш@email.com"

# Секретные ключи (НИКОГДА не коммитьте!)
export DOCKER_HUB_TOKEN="xxxxxx"
export NPM_TOKEN="xxxxxx"

# Машинно-специфичные алиасы
alias mymachine='echo "Это моя личная машина"'
```

### Настройка prompt

Prompt собирает `config/prompt.sh`; `.bashrc` вызывает `prompt_build()` после
загрузки `.bashrc_local`. Вид по умолчанию:

```text
petr@host ~/Projects/bash-sync/scripts (main)
└─ $ ▶
```

Переменные задаются в `~/.bashrc_local`:

| Переменная | По умолчанию | Что делает |
|---|---|---|
| `CFG_PROMPT_ENABLED` | `true` | Полностью отключает сборку prompt |
| `CFG_PROMPT_MULTILINE` | `true` | Две строки или одна |
| `CFG_PROMPT_SHOW_USER` | `true` | Показывать `\u` |
| `CFG_PROMPT_SHOW_HOST` | `true` | Показывать `\h` |
| `CFG_PROMPT_SHOW_PATH` | `true` | Показывать путь |
| `CFG_PROMPT_PATH_STYLE` | `short` | `\w` (с `~`) или `\W` (только имя каталога) |
| `CFG_PROMPT_SHOW_GIT` | `true` | Показывать git-ветку |
| `CFG_PROMPT_SYMBOL` | `▶` | Символ в конце строки |
| `CFG_PROMPT_SECOND_PREFIX` | `└─ $ ` | Префикс второй строки |

`NO_GIT_PROMPT=1` по-прежнему отключает git-часть и имеет приоритет над
`CFG_PROMPT_SHOW_GIT`.

Примеры:

```bash
# Одна строка
export CFG_PROMPT_MULTILINE=false
export CFG_PROMPT_SYMBOL='❯'

# Только путь и ветка
export CFG_PROMPT_SHOW_USER=false
export CFG_PROMPT_SHOW_HOST=false
export CFG_PROMPT_SECOND_PREFIX=''
export CFG_PROMPT_SYMBOL='$'

# Полное переопределение
prompt_build() {
    PS1='\[\e[1;32m\]\u\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\] \$ '
}
```

### OS-specific настройки

Система автоматически определяет ОС и загружает соответствующий файл:

- **Windows**: `config/os/windows.sh`
- **Linux**: `config/os/linux.sh`
- **macOS**: `config/os/macos.sh`

## 🔄 Управление конфигурацией

### Обновление конфигурации

```bash
cd ~/bash-sync
./scripts/update.sh
source ~/.bashrc
```

### Dev-режим

Если репозиторий лежит в `~/bash-sync` или `~/Projects/bash-sync` и shell стартует
внутри него (включая подкаталоги), конфигурация загружается прямо из репозитория,
а не из `~/.bash-sync`. Это удобно при разработке: правки видны после `source ~/.bashrc`
без `update.sh`.

Нестандартный путь можно задать явно — корнем репозитория или каталогом `config`:

```bash
export BASH_SYNC_DEV_DIR="$HOME/path/to/bash-sync"
# или
export BASH_SYNC_DEV_DIR="$HOME/path/to/bash-sync/config"
```

Dev-режим не включается, если shell запущен вне репозитория, даже если переменная задана.
На Windows репозиторий в `D:/Project/bash-sync` подключается через `BASH_SYNC_DEV_DIR`
в `~/.bashrc_local` — Windows-пути не хардкодятся в `.bashrc`.

### Резервное копирование и восстановление

Резервные копии создаются автоматически при `install.sh` и `update.sh` в `~/.bash_backup/`.

```bash
# Восстановление .bashrc из backup
cp ~/.bash_backup/YYYYMMDD_HHMMSS/.bashrc.backup ~/.bashrc

# Восстановление .bashrc_local (если сохраняли вручную)
cp ~/.bash_backup/uninstall_YYYYMMDD_HHMMSS/.bashrc_local ~/
```

### Удаление

```bash
cd ~/bash-sync
./scripts/uninstall.sh
```

## 🛠️ Утилиты

### Проверка конфигурации

```bash
paths        # Показать текущие пути
bshtest      # Базовый тест конфигурации
reload       # Перезагрузить конфигурацию
edit-config  # Редактировать конфигурацию
logo         # Показать приветственный логотип
```

### Рабочие команды

#### Навигация

```bash
pro      # Перейти в корень проектов
proex    # Перейти в папку упражнений
..       # На уровень выше
...      # На два уровня выше
```

#### Git

```bash
gs       # git status
gck      # git checkout
gb       # git branch
gp       # git push
gpl      # git pull
```

#### Docker

```bash
docker-up      # Запустить контейнеры
docker-down    # Остановить контейнеры
docker-restart # Перезапустить контейнеры
```

## 📦 Поддерживаемые системы

- **Windows**: Git Bash, Cmder (WSL загружается как Linux)
- **Linux**: Debian/Ubuntu и производные (apt-алиасы); другие дистрибутивы получают
  базовый конфиг без `apt`-команд
- **macOS**: Terminal, iTerm2

## 🔍 Отладка

### Автоматические проверки

```bash
bash tests/smoke.sh   # smoke-тест: загрузка, ОС, алиасы, переопределение путей
shellcheck .bashrc config/*.sh config/os/*.sh scripts/*.sh tests/*.sh
```

Те же проверки запускаются в CI на каждый push и pull request
(Ubuntu / macOS / Windows Git Bash).

### Включение режима отладки

```bash
export BASH_CONFIG_DEBUG=true
source ~/.bashrc
```

### Проверка загрузки модулей

```bash
echo "BASH_CONFIG_LOADED: $BASH_CONFIG_LOADED"
echo "BASH_CONFIG_OS: $BASH_CONFIG_OS"
echo "PROJECTS_ROOT: $PROJECTS_ROOT"
```

### Проверка окружения

```bash
# Базовый тест (команда из helpers)
bshtest

# Или вручную
paths
echo "BASH_CONFIG_LOADED: $BASH_CONFIG_LOADED"
```

## 🐛 Решение проблем

### Конфигурация не загружается

1. Проверьте существование файлов:

```bash
ls -la ~/.bash-sync/
ls -la ~/.bashrc_local
```

2. Проверьте симлинк (если используете симлинк вместо копирования):

```bash
ls -la ~/.bash-sync
# При копировании: .bash-sync — каталог. При симлинке: .bash-sync -> ~/bash-sync/config
```

3. Если конфиг лежит в устаревшем `~/config` — запустите `./scripts/update.sh` для автоматической миграции (см. «Миграция с версии ~/config»).

4. Включите отладку:

```bash
export BASH_CONFIG_DEBUG=true
source ~/.bashrc
```

### PS1 показывает ошибку

Если возникает ошибка с `__git_ps1`, временно отключите git prompt:

```bash
# В .bashrc_local добавьте:
export NO_GIT_PROMPT=1
```

## 📦 Миграция с версии ~/config

Раньше конфигурация устанавливалась в `~/config`; теперь — в `~/.bash-sync` (скрытый каталог с именем проекта, без риска коллизий с другими утилитами).

### Автоматическая миграция

`scripts/update.sh` и `scripts/install.sh` переносят конфигурацию автоматически:

- обычный каталог `~/config` переносится (`mv`) в `~/.bash-sync` с сохранением ваших файлов;
- симлинк `~/config` удаляется, только если ведёт на конфигурацию bash-sync; симлинк на
  чужой каталог остаётся без изменений;
- если существуют обе папки, старая `~/config` бэкапится в `~/.bash_backup/migration_<timestamp>/`
  и удаляется; если бэкап не удался, каталог остаётся на месте.

Пока миграция не выполнена, `.bashrc` загружает конфиг из `~/config` (fallback) и выводит
жёлтое предупреждение — старая установка продолжает работать после `git pull`.

### Если `~/config` не похож на bash-sync

Скрипт не трогает чужой каталог или симлинк: выводит предупреждение и продолжает
установку/обновление в `~/.bash-sync`. `~/config` остаётся как есть.

Если вы уверены, что данные в `~/config` не нужны, перенесите или удалите каталог вручную
и запустите `update.sh` заново. После этого `source ~/.bashrc` загрузит новый путь.

## 📝 Миграция со старой системы

Если у вас уже есть настройки:

1. **Перенесите алиасы** из `~/.bash_aliases` в `~/.bashrc_local` (или в личный
   оверлей, см. `docs/plan-personal-layer.md`)
2. **Настройте пути** через `PROJECTS_ROOT` или переопределите функции `*_path`
   в `~/.bashrc_local`
3. **Создайте** `~/.bashrc_local` с машинно-специфичными настройками
4. **Запустите** `./scripts/install.sh` для установки

## 🧪 Разработка и качество кода

В проекте настроены инструменты качества кода:

| Инструмент | Назначение |
|---|---|
| [ShellCheck](https://www.shellcheck.net/) | Статический анализ bash-скриптов |
| [shfmt](https://github.com/mvdan/sh) | Форматирование (настройки в `.editorconfig`) |
| [Bats](https://github.com/bats-core/bats-core) | Тесты загрузчика, скриптов, алиасов, путей и миграции |
| [pre-commit](https://pre-commit.com) | Git-хуки: линт и форматирование до коммита |

Всё проверяется автоматически в CI (GitHub Actions) на каждый push и pull request.

### Установка инструментов

```bash
./scripts/dev-setup.sh   # Linux (в ~/.local/bin, без sudo) и macOS (через Homebrew)
```

### Полезные команды

```bash
shellcheck config/*.sh config/os/*.sh scripts/*.sh   # линт скриптов
shellcheck -s bash .bashrc                           # линт .bashrc
shfmt -d . .bashrc                                   # проверка форматирования
shfmt -w . .bashrc                                   # применить форматирование
bats tests/                                          # запустить тесты
pre-commit run --all-files                           # все хуки по всем файлам
```

## 🤝 Вклад в проект

1. Форкните репозиторий
2. Создайте ветку для ваших изменений
3. Внесите изменения в соответствующие модули
4. Протестируйте на всех ОС (Windows/Linux/macOS)
5. Отправьте pull request

## 📄 Лицензия

MIT License — свободное использование и модификация. Полный текст — в файле [LICENSE](LICENSE).

## 🔗 Полезные ссылки

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Git Documentation](https://git-scm.com/doc)
- [Dotfiles Best Practices](https://dotfiles.github.io/)

---

**Примечание**: Все секретные данные (токены, пароли, ключи) должны храниться только в `~/.bashrc_local`, который НЕ добавляется в Git репозиторий!
