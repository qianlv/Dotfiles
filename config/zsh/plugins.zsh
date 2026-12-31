# 插件列表，以及所有必须在 `source $ZSH/oh-my-zsh.sh` 之前生效的设置。
#
# oh-my-zsh 自带插件：https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins
# 第三方插件由 bootstrap.sh 克隆到 $ZSH_CUSTOM/plugins/<名字>，所以这里的插件名就是目录名。

plugins=(
  # ---- oh-my-zsh 自带 ----
  git
  golang
  command-not-found
  extract
  colored-man-pages
  safe-paste                  # 粘贴多行命令时不会立刻执行
  autopep8
  python
  rust
  pip
  tmux
  fzf
  sudo
  virtualenv
  npm
  node
  nodenv
  gh
  # nvm 不走插件，改为按需加载，见 env.zsh

  # ---- 第三方 ----
  zsh-completions
  fzf-tab                     # Tab 补全时用 fzf 选择，必须排在下面两个之前
  z.lua
  translate-shell
  zsh-better-npm-completion
  zsh-autosuggestions
  zsh-syntax-highlighting    # 必须放在最后一个
)

# zsh-autosuggestions 建议文字的颜色
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#9ed072,bold'
