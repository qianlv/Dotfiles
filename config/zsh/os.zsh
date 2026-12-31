# 跟操作系统相关的设置

case "$OSTYPE" in
  darwin*)
    # Homebrew 装在 /opt/homebrew（Apple Silicon）或 /usr/local（Intel）下的 llvm 和 gcc
    for _dir in /opt/homebrew/opt/{llvm,gcc}/bin /usr/local/opt/{llvm,gcc}/bin; do
      [[ -d "$_dir" ]] && path=("$_dir" "${path[@]}")
    done
    unset _dir
    alias awk=gawk
    alias ls="gls --color"
    alias ubuntu='multipass shell'
    ;;
  linux*)
    # WSL：WSLg 让 Linux 的 GUI 程序能显示在 Windows 上
    # https://stackoverflow.com/questions/61110603/how-to-set-up-working-x11-forwarding-on-wsl2
    if grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
      export DISPLAY="${DISPLAY:-:0}"
    fi
    ;;
esac

# 只有在终端不支持 256 色时才改 TERM。
# 不要无条件覆盖：那会丢掉 truecolor，进 tmux 后也会把 TERM 改错。
case "$TERM" in
  "" | dumb | linux | cons25 | xterm) export TERM=xterm-256color ;;
esac
