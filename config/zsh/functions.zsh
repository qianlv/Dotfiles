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

# 在 shell 里切换 herdr workspace（对应 tmux 的 tm）：
#   hr             切回上一个 workspace
#   hr <名字>      切到该 workspace，不存在就用当前目录新建
# workspace 名可以带空格，也可以直接写 workspace ID（如 w2）或编号。
_herdr_ws_parse() {
  python3 -c '
import json, sys
mode = sys.argv[1]
arg = sys.argv[2] if len(sys.argv) > 2 else ""
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(1)
ws = data.get("result", {}).get("workspaces", [])
if mode == "current":
    for w in ws:
        if w.get("focused"):
            print(w.get("workspace_id", ""))
            break
elif mode == "find":
    for w in ws:
        if (w.get("label") == arg
            or w.get("workspace_id") == arg
            or str(w.get("number")) == arg):
            print(w.get("workspace_id", ""))
            break
elif mode == "exists":
    if any(w.get("workspace_id") == arg for w in ws):
        print(arg)
elif mode == "labels":
    for w in ws:
        label = w.get("label", "")
        if label:
            print(label)
' "${1-}" "${2-}"
}

_herdr_start_server() {
  nohup herdr server >/dev/null 2>&1 </dev/null &
  local i
  for i in {1..50}; do
    herdr workspace list >/dev/null 2>&1 && return 0
    sleep 0.1
  done
  return 1
}

hr() {
  command -v herdr >/dev/null 2>&1 || { print -u2 '找不到 herdr'; return 127; }

  local state_dir="${XDG_STATE_HOME:-$HOME/.local/state}"
  local last_file="$state_dir/herdr-last-workspace"
  local ws_json cur last target

  # 确保 herdr server 在运行；第一次在外面运行 hr 时顺手启动它
  if ! ws_json="$(herdr workspace list 2>/dev/null)"; then
    _herdr_start_server || { print -u2 '启动 herdr server 失败'; return 1; }
    ws_json="$(herdr workspace list)" || return 1
  fi

  cur="${HERDR_WORKSPACE_ID:-}"
  [[ -z $cur ]] && cur="$(print -r -- "$ws_json" | _herdr_ws_parse current)"

  if (( $# == 0 )); then
    # 像 tm 一样切回上一个 workspace
    if [[ ! -r $last_file ]]; then
      print -u2 '还没有上一个 workspace'
      return 1
    fi
    last="$(<"$last_file")"
    target="$(print -r -- "$ws_json" | _herdr_ws_parse exists "$last")"
    if [[ -z $target || $target == $cur ]]; then
      print -u2 '上一个 workspace 不存在或是当前 workspace'
      return 1
    fi
    print -r -- "$cur" >| "$last_file"
    herdr workspace focus "$target" >/dev/null || return 1
  else
    local name="$*"
    target="$(print -r -- "$ws_json" | _herdr_ws_parse find "$name")"
    if [[ -z $target ]]; then
      # 不存在：用当前目录新建 workspace 并切换过去
      command mkdir -p "$state_dir"
      [[ -n $cur ]] && print -r -- "$cur" >| "$last_file"
      herdr workspace create --label "$name" --cwd "$PWD" --focus >/dev/null || return 1
    elif [[ $target != $cur ]]; then
      command mkdir -p "$state_dir"
      [[ -n $cur ]] && print -r -- "$cur" >| "$last_file"
      herdr workspace focus "$target" >/dev/null || return 1
    fi
  fi

  # 在 herdr 外面（普通终端）就附加进去；在 herdr 的 pane 里只切换当前视图
  [[ -z $HERDR_ENV ]] && exec herdr
  return 0
}

# Tab 补全 hr 的 workspace 名
_herdr_workspaces() {
  local -a workspaces
  workspaces=("${(@f)$(herdr workspace list 2>/dev/null | _herdr_ws_parse labels)}")
  (( ${#workspaces} )) && _describe 'herdr workspace' workspaces
}
compdef _herdr_workspaces hr
