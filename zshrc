# ~/.zshrc
#
# 这个文件由 Dotfiles 仓库管理（bootstrap.sh 用 GNU Stow 把它链接到 ~）。
# 要改请改仓库里的原件：~/Dotfiles/zshrc 和 ~/Dotfiles/config/zsh/
#
# 结构：
#   .zshrc                        入口：加载 oh-my-zsh，再依次加载下面的模块
#   ~/.config/zsh/plugins.zsh     插件列表，以及必须在 oh-my-zsh 之前生效的设置
#   ~/.config/zsh/env.zsh         环境变量、PATH、nvm 按需加载
#   ~/.config/zsh/options.zsh     历史等选项
#   ~/.config/zsh/aliases.zsh     别名
#   ~/.config/zsh/functions.zsh   自定义函数
#   ~/.config/zsh/keybinds.zsh    快捷键
#   ~/.config/zsh/os.zsh          跟操作系统相关的设置（macOS / Linux / WSL）
#   ~/.config/zsh/local.zsh       本机专用配置，不进 git，存在才会加载
#
# 提示符由 Starship 提供，配置在 ~/.config/starship.toml

ZSH_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

# ---- oh-my-zsh -------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""                      # 不用 oh-my-zsh 自带的主题

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH_CONFIG/plugins.zsh"
  source "$ZSH/oh-my-zsh.sh"
else
  echo "找不到 oh-my-zsh（$ZSH），请先运行 ~/Dotfiles/bootstrap.sh" >&2
fi

# ---- 自己的模块 -------------------------------------------------------------------
for _module in env options aliases functions keybinds os; do
  [[ -r "$ZSH_CONFIG/$_module.zsh" ]] && source "$ZSH_CONFIG/$_module.zsh"
done
unset _module

# 本机专用配置
[[ -r "$ZSH_CONFIG/local.zsh" ]] && source "$ZSH_CONFIG/local.zsh"

# ---- 提示符 ----------------------------------------------------------------------
command -v starship >/dev/null && eval "$(starship init zsh)"

