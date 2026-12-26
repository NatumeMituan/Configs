set -l os (uname)

fish_add_path -g ~/.local/bin

# homebrew: https://github.com/Homebrew/brew
string match -q "Darwin" $os;
    and eval "$(/opt/homebrew/bin/brew shellenv)";
    or  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

set -g fish_greeting
set -g fish_key_bindings fish_vi_key_bindings
set -gx XDG_CONFIG_HOME ~/.config

# address the issue that fish sets wrong colors in ssh/wsl
# see: set_color --help
set -gx fish_term24bit 1

# nvim: https://github.com/neovim/neovim
if type -q nvim
    set -gx VISUAL nvim
    set -gx EDITOR nvim
abbr -a nd 'nvim -d'
else
    set -gx VISUAL vim
    set -gx EDITOR vim
end

abbr -a e $EDITOR
abbr -a fc "$EDITOR ~/.config/fish/config.fish"
abbr -a fr 'source ~/.config/fish/config.fish'

abbr -a tk 'take'
abbr -a rm-rf 'rm -rf'
abbr -a --position anywhere @p '~/playground'
abbr -a --position anywhere @r '~/repos'
abbr -a --position anywhere @c '~/repos/configs'
abbr -a --position anywhere @f '~/repos/configs/fish'
abbr -a --position anywhere -- H '--help'
abbr -a --position anywhere -- V '--version'
abbr -a --position anywhere L '| less'
abbr -a --position anywhere F '| fzf'
string match -q "Darwin" $os;
    and abbr -a --position anywhere C '| pbcopy'
    or  abbr -a --position anywhere C '| xclip -selection clipboard'


# less
set -gx LESS '-sRiM -Dd+b$Du+y$ --incsearch --use-color'

if type -q bat
    set -gx BAT_THEME 'Catppuccin Macchiato'
    abbr -a b 'bat'
end

# https://github.com/catppuccin/fzf?tab=readme-ov-file#usage
set -gx FZF_DEFAULT_OPTS "\
--color=bg+:#363A4F,bg:#24273A,spinner:#F4DBD6,hl:#ED8796 \
--color=fg:#CAD3F5,header:#ED8796,info:#C6A0F6,pointer:#F4DBD6 \
--color=marker:#B7BDF8,fg+:#CAD3F5,prompt:#C6A0F6,hl+:#ED8796 \
--color=selected-bg:#494D64 \
--color=border:#6E738D,label:#CAD3F5"

# fzf: https://github.com/junegunn/fzf
if type -q fzf
    # https://github.com/junegunn/fzf?tab=readme-ov-file#key-bindings-for-command-line
    # - preview with no decoration but number, and color
    # - <C-/> to cycle through how preview windows is displayed
    set -gx FZF_CTRL_T_OPTS "
      --walker-skip .git,node_modules,target
      --preview 'bat -n --color=always {}'
      --bind 'ctrl-/:change-preview-window(down|hidden|)'"

    string match -q "Darwin" $os;
        and set -l clipboard_cmd "pbcopy";
        or  set -l clipboard_cmd "xclip -selection clipboard"
    set -gx FZF_CTRL_R_OPTS "
      --with-nth 1,3.. 
      --bind 'alt-t:change-with-nth(2..|3..|1,3..)'
      --bind 'ctrl-y:execute-silent(echo -n {3..} | $clipboard_cmd)+abort'
      --color header:italic
      --header 'Press CTRL-Y to copy command into clipboard'"

    set -gx FZF_ALT_C_OPTS "
      --walker-skip .git,node_modules,target
      --preview 'eza --tree --all --level=2 --color=always --icons {}'"

    fzf --fish | source
end

abbr -a g git
abbr -a ga 'git add'
abbr -a gaa 'git add -A'
abbr -a gb 'git branch'
abbr -a gco 'git commit'
abbr -a gca 'git add -A && git commit -a'
abbr -a gd 'git diff'
abbr -a gdc 'git diff --cached'
abbr -a gdw 'git diff --word-diff'
abbr -a gdwc 'git diff --word-diff --cached'
abbr -a gdd 'git difftool'
abbr -a gddc 'git difftool --cached'
abbr -a gf 'git fetch'
abbr -a glo 'git log --oneline -5'
abbr -a gph 'git push'
abbr -a gpl 'git pull'
abbr -a gr 'git restore'
abbr -a gs 'git status'
abbr -a gsw 'git switch'

# Current date in UTC and ISO 8601 format
abbr -a now 'date -u +%Y-%m-%dT%H:%M:%SZ'

# eza: https://github.com/eza-community/eza
abbr -a l   'eza --group-directories-last'
abbr -a ls  'eza --group-directories-last'
abbr -a ll  'eza --group-directories-last --long'
abbr -a la  'eza --group-directories-last --long --all'
abbr -a lai 'eza --group-directories-last --long --all --icons'
abbr -a li  'eza --group-directories-last --icons'
abbr -a lt  'eza --group-directories-last --tree'
abbr -a lat 'eza --group-directories-last --all --tree'
abbr -a lati 'eza --group-directories-last --all --tree --icons'

# lazygit
abbr -a lg 'lazygit'

# opencode
abbr -a oc 'opencode'

# zoxide
if type -q zoxide
    # https://github.com/ajeetdsouza/zoxide?tab=readme-ov-file#installation
    zoxide init fish | source

    # https://github.com/ajeetdsouza/zoxide?tab=readme-ov-file#environment-variables
    # options to pass to fzf; {2} in preview to skip the frecency score ({1})
    set -gx _ZO_FZF_OPTS "
      --walker-skip .git,node_modules,target
      --preview 'eza --tree --all --level=2 --color=always --icons {2}'
      $FZF_DEFAULT_OPTS"
end

# starship
starship init fish | source

if status is-interactive
    # Commands to run in interactive sessions can go here
    # if type -q fastfetch
    #     fastfetch
    # end
end

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :
