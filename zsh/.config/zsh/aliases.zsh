# 别名
# 放在 oh-my-zsh 之后加载；sudo 插件会保证命令前面加了 sudo 之后别名照样生效。

# ---- 编辑器 ----
alias vim='nvim'
alias rvim='/usr/bin/vim'

# ---- C++ / CMake ----
alias cm='cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=1 -DCMAKE_TOOLCHAIN_FILE=~/vcpkg/scripts/buildsystems/vcpkg.cmake -B build -GNinja -DCMAKE_BUILD_TYPE=Debug'
alias cmr='cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=1 -DCMAKE_TOOLCHAIN_FILE=~/vcpkg/scripts/buildsystems/vcpkg.cmake -B build -GNinja -DCMAKE_BUILD_TYPE=Release'
alias cmb='cmake --build build'
alias cmfb='cmake --build build --target clean; cmb'
alias bmake='bear -- make'
alias bgcc='bear -- gcc'
alias bg++='bear -- g++'
alias bclang='bear -- clang'
alias bclang++='bear -- clang++'

# ---- 系统 ----
# pbcopy / pbpaste 是 oh-my-zsh 的 clipcopy / clippaste（WSL 下用 clip.exe / powershell.exe）
alias open='open_command'
alias tmux='tmux -2'
alias pbcopy=clipcopy
alias pbpaste=clippaste

# ---- 翻译（translate-shell 插件提供的 trans 命令）----
alias transcn="trans -t zh-CN"
alias transen="trans -t en"

# ---- 独立的旧版 nvim 配置 ----
# NVIM_APPNAME 指定后，nvim 改用 ~/.config/<名字> 作为配置目录

ASTRO_CONFIG=~/.config/astronvim4
alias astro="NVIM_APPNAME=astronvim4 nvim"

COC_CONFIG=~/.config/astronvim_coc
alias coc="NVIM_APPNAME=astronvim_coc nvim"
