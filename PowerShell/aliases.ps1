# https://github.com/g0t4/pwsh-abbr

# PowerShell
abbr which 'Get-Command'
abbr new 'New-Item'
abbr touch 'New-Item'
abbr rm-rf 'Remove-Item -Recurse -Force'

# function
abbr tk 'take'

# Editor
abbr e 'nvim'

# bat
abbr b 'bat'

# eza
abbr l    'eza --group-directories-last'
abbr ll   'eza --group-directories-last --long'
abbr la   'eza --group-directories-last --long --all'
abbr li   'eza --group-directories-last --icons'
abbr lai  'eza --group-directories-last --long --all --icons'
abbr lt   'eza --group-directories-last --tree'
abbr lat  'eza --group-directories-last --all --tree'
abbr lati 'eza --group-directories-last --all --tree --icons'

# fzf
abbr fe 'Get-ChildItem ENV: | fzf'

# git
abbr g 'git'
abbr gf 'git fetch'
abbr gs 'git status' 
abbr glg 'git log'
abbr glo 'git log --oneline -5'
abbr gsw 'git switch'
abbr gb 'git branch'
abbr ga 'git add'
abbr gaa 'git add -A'
abbr gco 'git commit'
abbr gca 'git add -A; git commit'
abbr gph 'git push'
abbr gpl 'git pull'
abbr gd 'git diff'
abbr gdc 'git diff --cached'
abbr gr 'git restore'

# gsudo
abbr sudo 'gsudo --loadProfile'

# lazygit
abbr lg 'lazygit'

# scoop
abbr scp 'scoop'
