# 自定义函数

# Ctrl-H 调用（按键绑定在 keybinds.zsh）：
#   Enter   查看选中的手册
#   Alt+C   预览切换为 cht.sh
#   Alt+M   预览切换回 man
#   Alt+T   预览切换为 tldr
fzf-man-widget() {
  batman="man {1} | col -bx | bat --language=man --plain --color always --theme=\"gruvbox-dark\""
   man -k . | sort \
   | awk -v cyan=$(tput setaf 6) -v blue=$(tput setaf 4) -v res=$(tput sgr0) -v bld=$(tput bold) '{ $1=cyan bld $1; $2=res blue;} 1' \
   | fzf  \
      -q "$1" \
      --ansi \
      --tiebreak=begin \
      --prompt=' Man > '  \
      --preview-window '50%,rounded,<50(up,85%,border-bottom)' \
      --preview "${batman}" \
      --bind "enter:execute(man {1})" \
      --bind "alt-c:+change-preview(cht.sh {1})+change-prompt(ﯽ Cheat > )" \
      --bind "alt-m:+change-preview(${batman})+change-prompt( Man > )" \
      --bind "alt-t:+change-preview(tldr --color=always {1})+change-prompt(ﳁ TLDR > )"
  zle reset-prompt
}

# 在 shell 里切换 tmux 会话：
#   tm          切回上一个会话
#   tm <名字>   切到该会话，不存在就新建
tm() {
  if [ -z $1 ]; then
    tmux switch-client -l
  else
    if [ -z "$TMUX" ]; then
      tmux new-session -As $1
    else
      if ! tmux has-session -t $1 2>/dev/null; then
        TMUX= tmux new-session -ds $1
      fi
      tmux switch-client -t $1
    fi
  fi
}

# Tab 补全 tm 的会话名
_tmux_sessions() {
  local -a sessions
  sessions=("${(@f)$(tmux list-sessions -F '#{session_name}' 2>/dev/null)}")
  (( ${#sessions} )) && _describe 'tmux session' sessions
}
compdef _tmux_sessions tm
