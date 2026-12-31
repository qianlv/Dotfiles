# 环境变量

typeset -U path                      # PATH 去重，重复 source ~/.zshrc 也不会越变越长

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

export PYTHONPYCACHEPREFIX=/tmp/pycache
export GOBIN="$HOME/go/bin"
path=("$HOME/.local/bin" "$GOBIN" "${path[@]}")

# ---- nvm：按需加载 ---------------------------------------------------------------
# nvm.sh 每次加载要几十毫秒，所以不主动加载，只做两件事：
#   1. 把默认版本的 node 目录直接放进 PATH，子进程（nvim/Mason、脚本）也能找到 node/npm
#   2. 把 nvm 包成一个函数，第一次敲 nvm 时才真正加载
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

# 把 nvm 的 default 别名解析成一个已经安装的版本目录，找不到就不输出
_nvm_default_bin() {
  setopt local_options null_glob     # 没有匹配时不要报错

  local node_root="$NVM_DIR/versions/node"
  local want="node"
  local -a candidates

  [[ -r "$NVM_DIR/alias/default" ]] && want="$(<"$NVM_DIR/alias/default")"
  # lts/<代号> 指向 alias/lts/<代号> 里记录的具体版本
  [[ $want == lts/* && -r "$NVM_DIR/alias/$want" ]] && want="$(<"$NVM_DIR/alias/$want")"

  case $want in
    node)
      candidates=("$node_root"/v*(nOn))                    # node = 已安装的最新版本
      ;;
    *)
      want="v${want#v}"
      [[ $want == *.* ]] || want="$want."                  # 只写了主版本号（如 20）时按前缀匹配
      candidates=("$node_root"/"$want"*(nOn))
      ;;
  esac
  (( ${#candidates} )) || return 0
  local best="${candidates[1]}"
  [[ -d "$best/bin" ]] && best="$best/bin"     # node/npm 都在版本目录的 bin 下
  printf '%s\n' "$best"
}

_nvm_bin="$(_nvm_default_bin)"
[[ -n "$_nvm_bin" && -d "$_nvm_bin" ]] && path=("$_nvm_bin" "${path[@]}")
unset _nvm_bin
unfunction _nvm_default_bin

nvm() {
  unset -f nvm                       # 加载 nvm.sh 时它会定义真正的 nvm 函数
  [[ -s "$NVM_DIR/nvm.sh" ]] || { echo "找不到 $NVM_DIR/nvm.sh" >&2; return 127; }
  source "$NVM_DIR/nvm.sh"
  # nvm 自带的是 bash 补全，oh-my-zsh 已经启用了 bashcompinit，可以直接用
  [[ -s "$NVM_DIR/bash_completion" ]] && ZSH_VERSION= source "$NVM_DIR/bash_completion"
  nvm "$@"
}
