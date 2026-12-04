#!/bin/bash
# ============================================================================
# BASH ALIASES
# ============================================================================

# Bash
alias c='clear'
alias pro='cd_safe "$PROJECTS_ROOT"'
alias proex='cd_safe "$(exercises_root)"'
#alias ls='ls -hF -1 --color=tty --sort=extension' # альтернативный вариант ls
# GNU и BSD/macOS поддерживают разные флаги: на macOS GNU-вариант падает.
if [ "${BASH_CONFIG_OS:-}" = "macos" ]; then
    alias ls='ls -G -1A'
elif command ls --version >/dev/null 2>&1; then
    alias ls='ls -cvA --block-size=K --group-directories-first -1 --color=always'
else
    alias ls='ls -1A'
fi
alias grep='grep --color=auto'
alias bshr='if [ -f ~/.bashrc ]; then source ~/.bashrc && echo -e "${CL_GREEN}✓ ${CL_RESET}bash settings loaded from ${CL_GREEN}~/.bashrc${CL_RESET}"; else echo -e "${CL_RED}~/.bashrc not found!${CL_RESET}"; fi'
alias bshtest='bash_test'
alias edit-config='edit_config'

alias ..='cd ..'
alias ...='cd ../..'

# Logo
alias logo='show_logo'

# VSCode
# alias vsc='/c/Users/maest/AppData/Local/Programs/Microsoft\ VS\ Code/Code.exe'

# Node.js
# NB: алиасы не поддерживают позиционные параметры ($@/$*),
# аргументы дописываются в конец автоматически при вызове
alias i='npm i'
alias ci='npm ci'
alias s='npm start'
alias sd='npm start deploy'
alias list='npm list --depth=0'
alias is='i && s'

# Vite
alias dv='npm run dev'
alias idv='i && dv'

# Git
alias a='git add .'
alias gcom='git commit -m'
alias agcom='a && git commit -m'
alias gf='git fetch'
alias gs='git status'
alias gl='git log --pretty=format:"%C(yellow)%h %C(magenta)%ad %C(blue)| %C(white)%s%d %C(green)[%an]" --date=short --graph --max-count=40'
alias gp='git push'
alias gpom='git push origin master'
alias gpsu='git push --set-upstream'
alias gpsuo='git push --set-upstream origin'
alias gpl='git pull'
alias grb='git rebase'
alias grbs='git pull --rebase'
alias gck='git checkout'
alias gckb='git checkout -b'
alias gsw='git switch'
alias gswc='git switch -c'
alias gb='git branch'
alias gbd='git branch -d'
alias grv='git review'
alias gcoma='git commit --amend'
alias agcoma='a && git commit --amend'
alias gupm='gck master && grbs'
alias grbm='grb master'
alias grch='git rm --cached'     # удаляем файл из индекса, оставляя его в рабочем каталоге
alias grchf='git rm -r --cached' # удаляем каталог из индекса, оставляя его в рабочем каталоге

alias gcherry='git cherry -v master && git cherry -v master | wc -l'

alias agrbc='a && git rebase --continue'
alias grba='git rebase --abort'

# PolyTsifra
# Marketplace
# Пути вычисляются функциями из paths.sh в момент вызова (позднее связывание),
# поэтому переопределение PROJECTS_ROOT в .bashrc_local подхватывается автоматически
alias osmohub='cd_safe "$(osmohub_path)"'
alias stroybase='cd_safe "$(marketplace_path)"'
# переключаемся на актуальную ветку marketplace_<имя>
# функция, а не алиас: аргумент подставляется в середину команды
gckam() { git checkout "marketplace_$1"; }
alias gckdev='git checkout dev'
alias osmostart='stroybase && ./start.sh front'
alias osmorun='stroybase && docker compose exec node npm run dev'
alias osmoser='osmohub && docker compose exec node npm run chat-server'
alias osmobook='docker compose exec node npm run storybook'
alias osmoswag='stroybase && docker compose exec app php artisan l5-swagger:generate'
alias osmoseed='stroybase && docker compose exec app php artisan migrate:fresh --seed'

# TSUS Mobile
alias mob='cd_safe "$(tsus_mobile_path)"'                                                            # папка моблильного приложения ЦУС
alias mcls='npm cache clean --force && rm -rf node_modules && npm install && npx expo start --clear' # чистый запуск приложения react native с очисткой кэша и удалением node_modules
alias mobcls='mob && mcls'
alias mobs='mob && npx expo start --clear'
alias mobupd='mob && gf && gpl'

alias docker-up='docker compose up -d --build'
alias docker-down='docker compose down'
alias docker-restart='docker-down && docker-up'
alias docker-stop='docker stop $(docker ps -qa) && docker rm $(docker ps -qa)'
alias docker-migrate='docker compose exec app php artisan migrate:fresh --seed && docker compose exec app-chat php artisan migrate:fresh --seed'

alias composer-install='composer install && chat-composer install'
# alias npm-install='npm ci && npm run build'
alias migrate-fresh='php artisan migrate:fresh --seed && chat-php artisan migrate:fresh --seed'
