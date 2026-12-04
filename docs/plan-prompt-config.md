# План: настраиваемый prompt

Дата: 2026-12-03
Статус: реализовано 2026-12-04 — prompt вынесен в `config/prompt.sh`, вид по умолчанию не изменён.
Цель: дать пользователю настраивать строку приглашения через конфиг, не редактируя `.bashrc`
и не меняя текущий вид на машинах, где настройки не заданы.

## 1. Текущее состояние

Prompt собирается в `.bashrc:170-195` (SECTION 6) после загрузки конфигурации.
Сейчас он выглядит так:

```text
petr@u1-ASUS-A516JA ~/Projects/bash-sync/scripts (main)
└─ $ ▶
```

Фактическая сборка:

- первая строка: `user@host path` + git-ветка;
- вторая строка: `└─ $ ▶ `;
- цвета берутся из `CL_*`;
- git-часть отключается через `NO_GIT_PROMPT=1`;
- всё остальное жёстко зашито в `.bashrc`.

Проблемы:

- нельзя поменять символ, убрать user/host, сделать одну строку, изменить префикс;
- логика prompt живёт в `.bashrc`, а не в модуле;
- пользователю приходится переопределять весь PS1 вручную;
- нет тестов на prompt.

## 2. Решение

Новый модуль `config/prompt.sh`, который:

- загружается после `config/git.sh` (нужен `__git_ps1`) и до `aliases.sh`;
- определяет `CFG_PROMPT_*` и функцию `prompt_build()`;
- по умолчанию собирает **точно такой же** prompt, как сейчас;
- позволяет переопределить `prompt_build()` в `.bashrc_local` или личном оверлее.

`.bashrc` в SECTION 6 оставляет только вызов:

```bash
if [ "${BASH_CONFIG_LOADED:-}" = "true" ] && declare -F prompt_build >/dev/null; then
    prompt_build
fi
```

Fallback PS1 из SECTION 2 остаётся на случай, если конфиг не загрузился.

Порядок загрузки после изменения:

```text
config → colors → logo → messages → helpers → paths → os/* → git → prompt → aliases
→ user-overlay → .bashrc_local → prompt_build()
```

`prompt_build()` вызывается после `.bashrc_local`, поэтому переопределение функции
в локальном файле сработает.

## 3. Переменные

```bash
# config/prompt.sh
CFG_PROMPT_ENABLED=true
CFG_PROMPT_MULTILINE=true
CFG_PROMPT_SHOW_USER=true
CFG_PROMPT_SHOW_HOST=true
CFG_PROMPT_SHOW_PATH=true
CFG_PROMPT_PATH_STYLE=short      # short = \w, basename = \W
CFG_PROMPT_SHOW_GIT=true         # NO_GIT_PROMPT=1 остаётся совместимым
CFG_PROMPT_SYMBOL='▶'
CFG_PROMPT_SECOND_PREFIX='└─ $ '
```

### Таблица

| Переменная | Значение по умолчанию | Что делает |
|---|---|---|
| `CFG_PROMPT_ENABLED` | `true` | Полностью отключает сборку prompt |
| `CFG_PROMPT_MULTILINE` | `true` | Две строки или одна |
| `CFG_PROMPT_SHOW_USER` | `true` | Показывать `\u` |
| `CFG_PROMPT_SHOW_HOST` | `true` | Показывать `@\h` |
| `CFG_PROMPT_SHOW_PATH` | `true` | Показывать путь |
| `CFG_PROMPT_PATH_STYLE` | `short` | `\w` (с `~`) или `\W` (только имя каталога) |
| `CFG_PROMPT_SHOW_GIT` | `true` | Показывать ветку |
| `CFG_PROMPT_SYMBOL` | `▶` | Символ в конце |
| `CFG_PROMPT_SECOND_PREFIX` | `└─ $ ` | Префикс второй строки |

Совместимость: если задан `NO_GIT_PROMPT=1`, git-часть не показывается, даже если
`CFG_PROMPT_SHOW_GIT=true`.

Цвета на первом этапе остаются внутри `prompt_build()` (через `CL_*`). Отдельные
`CFG_PROMPT_COLOR_*` можно добавить позже, если понадобится. Для полного контроля
пользователь переопределяет `prompt_build()`.

## 4. Примеры настройки

### Оставить как сейчас

Ничего не задавать. Вид не меняется.

### Одна строка

```bash
# ~/.bashrc_local
export CFG_PROMPT_MULTILINE=false
export CFG_PROMPT_SYMBOL='❯'
```

Результат:

```text
petr@host ~/Projects/bash-sync (main) ❯
```

### Только путь и ветка

```bash
export CFG_PROMPT_SHOW_USER=false
export CFG_PROMPT_SHOW_HOST=false
export CFG_PROMPT_SECOND_PREFIX=''
export CFG_PROMPT_SYMBOL='$'
```

Результат:

```text
~/Projects/bash-sync (main)
$
```

После символа автоматически добавляется пробел; в примере он не виден.

### Полное переопределение

```bash
# ~/.bashrc_local или ~/.bash-sync-user/prompt.sh
prompt_build() {
    PS1='\[\e[1;32m\]\u\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\] \$ '
}
```

Так как `.bashrc` вызывает `prompt_build()` после загрузки `.bashrc_local`, эта функция
полностью заменит стандартную.

## 5. Реализация `prompt_build()`

Логика:

1. Если `CFG_PROMPT_ENABLED != true` — выйти, оставив fallback PS1.
2. Собрать первую строку из включённых частей:
   - user (цвет `CL_GREEN_BOLD_BRIGHT`);
   - `@host` (цвет `CL_GREEN_BRIGHT`);
   - path (цвет `CL_WHITE`);
   - git (цвет `CL_CYAN_BOLD_BRIGHT`).
3. Если `CFG_PROMPT_MULTILINE=true` — добавить `\n` и вторую строку:
   - `CFG_PROMPT_SECOND_PREFIX` (цвет `CL_GREEN`);
   - `CFG_PROMPT_SYMBOL`;
   - пробел и `CL_WHITE_BRIGHT`.
4. Обязательно оборачивать ANSI-коды в `\[ \]`, иначе readline сломает перенос строк.
5. Git-часть: `$(__git_ps1)` внутри PS1, чтобы ветка обновлялась при каждом prompt.

Важно: не вызывать `__git_ps1` при сборке PS1, только подставлять команду в строку.
Иначе ветка зафиксируется на момент загрузки конфига.

## 6. Стартовое приветствие

Отдельно от prompt можно вынести приветствие из `config/main.sh:150-157`:

```text
✓ Bash config loaded from: /home/user/.bash-sync
  OS: linux, Projects: /home/user/Projects
```

Предлагаемые переменные:

```bash
CFG_SHOW_WELCOME=true
CFG_WELCOME_SHOW_CONFIG=true
CFG_WELCOME_SHOW_OS=true
CFG_WELCOME_SHOW_PROJECTS=true
```

Логотип уже управляется `CFG_SHOW_LOGO`. Это можно сделать вторым шагом, чтобы не
смешивать с prompt. По умолчанию вывод не меняется.

## 7. Тесты

Добавить `tests/prompt.bats`:

- по умолчанию `PS1` содержит `\u`, `\h`, `\w`, git-часть;
- `CFG_PROMPT_MULTILINE=false` убирает вторую строку;
- `CFG_PROMPT_SHOW_USER=false` убирает `\u`;
- `CFG_PROMPT_SHOW_HOST=false` убирает `\h`;
- `CFG_PROMPT_SHOW_PATH=false` убирает путь;
- `CFG_PROMPT_PATH_STYLE=basename` использует `\W`;
- `NO_GIT_PROMPT=1` убирает git-часть;
- `CFG_PROMPT_SYMBOL='❯'` попадает в PS1;
- переопределение `prompt_build()` в `.bashrc_local` работает;
- `CFG_PROMPT_ENABLED=false` оставляет fallback PS1 из `.bashrc`.

Проверять через `bash -i -c 'printf "%s" "$PS1"'` с подменённым `HOME`, как в
`tests/bashrc.bats`.

Дополнительно в `tests/smoke.sh`:

- после загрузки конфига `prompt_build` существует;
- `PS1` не пустой;
- в PS1 нет «голых» ANSI-кодов вне `\[ \]` (простая эвристика).

## 8. Документация

Обновить:

- `readme.md`: раздел «Настройка prompt», таблица `CFG_PROMPT_*`, примеры;
- `AGENTS.md`: порядок загрузки с `prompt`, правило про ANSI в `\[ \]`;
- `.bashrc_local` шаблон в `install.sh`: добавить закомментированные примеры
  `CFG_PROMPT_*`;
- `docs/roadmap.md`: отметить, что prompt вынесен.

## 9. Совместимость

- `NO_GIT_PROMPT=1` продолжает работать.
- Если `config/prompt.sh` отсутствует (старая установка), `.bashrc` просто не вызовет
  `prompt_build` и останется fallback PS1. После `update.sh` модуль появится.
- Цвета `CL_*` уже загружены к моменту вызова.
- На Windows Git Bash ANSI-коды работают в Windows Terminal; в старом `cmd.exe` — нет,
  но проект и сейчас требует современный терминал.

## 10. Порядок работ

- [x] Добавить `config/prompt.sh` с текущим видом по умолчанию.
- [x] Подключить модуль в `config/main.sh` (после `git.sh`).
- [x] Упростить SECTION 6 в `.bashrc` до вызова `prompt_build`.
- [x] Добавить `tests/prompt.bats` и smoke-проверки.
- [x] Обновить README/AGENTS/шаблон `.bashrc_local`.
- [ ] Отдельным шагом — настраиваемое стартовое приветствие (см. раздел 6).

## 11. Согласование вывода

По AGENTS.md любые изменения того, что видно в терминале, сначала согласуются.
В этом плане **вид по умолчанию не меняется**, поэтому реализацию можно делать без
согласования внешнего вида. Если позже захочется изменить сам вид (символ, цвета,
одна/две строки по умолчанию), нужно сначала показать пользователю точные строки
«до/после» и получить подтверждение.

## 12. Открытые вопросы

- Оставлять ли `CFG_PROMPT_PATH_STYLE=short` по умолчанию (сейчас `\w`).
- Нужен ли отдельный `CFG_PROMPT_COLOR_*` или достаточно переопределения функции.
- Нужен ли `prompt_preview` для быстрой проверки без перезапуска shell.
- Выносить ли приветствие в `config/welcome.sh` сразу или отдельным этапом.
