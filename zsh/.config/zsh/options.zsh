# 选项
# oh-my-zsh 已经设好了大部分常用选项，这里只补它没管的。

# ---- 历史 ------------------------------------------------------------------------
# oh-my-zsh 默认：HISTSIZE=50000、SAVEHIST=10000、share_history
SAVEHIST=50000                 # 落盘条数和内存一致，否则每次保存都会把更早的记录截掉
setopt HIST_FIND_NO_DUPS       # 翻历史时跳过重复的命令
setopt HIST_REDUCE_BLANKS      # 去掉命令里多余的空格
