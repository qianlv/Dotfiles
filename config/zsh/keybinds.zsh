# 快捷键
# oh-my-zsh 默认是 emacs 键位（见 $ZSH/lib/key-bindings.zsh）。

# Ctrl-H：用 fzf 浏览 man 手册，函数在 functions.zsh
zle -N fzf-man-widget
bindkey '^h' fzf-man-widget
