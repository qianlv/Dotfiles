#!/usr/bin/env bash
#
# Dotfiles 一键安装。在新机器上：
#
#     git clone git@github.com:qianlv/Dotfiles.git ~/Dotfiles
#     ~/Dotfiles/bootstrap.sh
#
# 可以重复运行：已经装好的会跳过，oh-my-zsh 和插件会顺带更新。
#
# 已实测：Debian 13（WSL2）。macOS（Homebrew）和 Arch 的分支写好了，但还没在真机上验证过。

set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOCAL_BIN="$HOME/.local/bin"      # zsh 配置把这个目录放在 PATH 最前面
LOCAL_OPT="$HOME/.local/opt"
NVM_VERSION="v0.41.0"             # 新机器上安装 nvm 用的版本
TMP_DIR=""

SUDO=""
if [[ $EUID -ne 0 ]]; then
  SUDO="sudo"
fi

log() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m警告:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m错误:\033[0m %s\n' "$*" >&2; exit 1; }
cleanup() { [[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"; return 0; }
trap cleanup EXIT

# clone_or_update <url> <目录>：不存在就克隆，存在就快进更新
clone_or_update() {
  local url=$1 dir=$2
  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" pull --ff-only --quiet || warn "更新失败：$dir"
  elif [[ -e "$dir" ]]; then
    warn "$dir 已经存在但不是 git 仓库，跳过"
  else
    mkdir -p -- "${dir%/*}"
    git clone --depth 1 --quiet "$url" "$dir"
  fi
}

# github_latest_tag <owner/repo>：最新 release 的 tag，例如 v0.12.6
github_latest_tag() {
  local body
  body="$(curl -fsSL "https://api.github.com/repos/$1/releases/latest")"
  grep -m1 '"tag_name"' <<< "$body" | cut -d'"' -f4
}

# version_lt <a> <b>：a 小于 b 时返回成功（只比较数字部分，最多三段）
version_lt() {
  local -a a b
  local i
  IFS=. read -r -a a <<< "${1//[^0-9.]/}"
  IFS=. read -r -a b <<< "${2//[^0-9.]/}"
  for i in 0 1 2; do
    (( ${a[$i]:-0} < ${b[$i]:-0} )) && return 0
    (( ${a[$i]:-0} > ${b[$i]:-0} )) && return 1
  done
  return 1
}

# ---- 1. 系统软件包 ---------------------------------------------------------------
# ZSH_PKGS：zsh、tmux 配置用到的。NVIM_PKGS：Neovim 配置用到的（编译语法解析器、装 LSP 等）。
# Node 不走包管理器，统一由 nvm 管理，见第 4 步。
OS="$(uname -s)"
ID=""
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
fi

ZSH_PKGS=()
NVIM_PKGS=()
case "$OS" in
  Darwin)
    command -v brew >/dev/null || die "需要先安装 Homebrew：https://brew.sh"
    ZSH_PKGS=(zsh starship tmux fzf bat stow lua tealdeer)
    NVIM_PKGS=(neovim ripgrep fd lazygit python@3 tree-sitter go)
    ;;
  Linux)
    case "$ID" in
      debian | ubuntu)
        ZSH_PKGS=(zsh starship tmux fzf bat stow lua5.4 command-not-found tealdeer)
        NVIM_PKGS=(build-essential curl unzip ripgrep fd-find lazygit python3 python3-venv python3-pip)
        ;;
      arch)
        ZSH_PKGS=(zsh starship tmux fzf bat stow lua tealdeer)
        NVIM_PKGS=(base-devel curl unzip ripgrep fd lazygit python python-pip neovim tree-sitter go)
        ;;
      *)
        warn "不认识的发行版（${ID:-未知}），跳过软件包安装，请照 README 手动安装"
        ;;
    esac
    ;;
  *)
    die "不支持的系统：$OS"
    ;;
esac

if ((${#ZSH_PKGS[@]})); then
  log "安装软件包：${ZSH_PKGS[*]} ${NVIM_PKGS[*]}"
  if [[ "$OS" == Darwin ]]; then
    brew install "${ZSH_PKGS[@]}" "${NVIM_PKGS[@]}"
  elif [[ "$ID" == debian || "$ID" == ubuntu ]]; then
    $SUDO apt-get update --quiet
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y "${ZSH_PKGS[@]}" "${NVIM_PKGS[@]}"
  else
    $SUDO pacman -S --needed --noconfirm "${ZSH_PKGS[@]}" "${NVIM_PKGS[@]}"
  fi
fi

# ---- 2. locale -------------------------------------------------------------------
# zsh 配置里 LANG=en_US.UTF-8。Linux 上要先生成这个 locale，否则每开一个 shell 都会报警告。
if [[ "$OS" == Linux ]] && ! locale -a 2>/dev/null | grep -qx 'en_US.utf8'; then
  log "生成 locale en_US.UTF-8"
  if [[ "$ID" == debian || "$ID" == ubuntu ]]; then
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y locales
  fi
  if [[ -f /etc/locale.gen ]]; then
    $SUDO sed -i -E 's/^# *en_US\.UTF-8 +UTF-8.*/en_US.UTF-8 UTF-8/' /etc/locale.gen
    $SUDO locale-gen
  else
    warn "找不到 /etc/locale.gen，请手动生成 en_US.UTF-8"
  fi
fi

# ---- 3. 命令别名链接 --------------------------------------------------------------
# Debian/Ubuntu 的 bat 和 fd 为了避免重名装成了 batcat / fdfind，补上常用名字。
mkdir -p "$LOCAL_BIN" "$LOCAL_OPT"
export PATH="$LOCAL_BIN:$PATH"   # 脚本里也把 ~/.local/bin 放在最前面，和 zsh 配置保持一致
link_cmd() { # link_cmd <想要的命令名> <实际的命令>
  if command -v "$2" >/dev/null 2>&1 && ! command -v "$1" >/dev/null 2>&1; then
    ln -sfn "$(command -v "$2")" "$LOCAL_BIN/$1"
  fi
}
link_cmd bat batcat
link_cmd fd fdfind

# ---- 4. nvm / Node ---------------------------------------------------------------
# zsh 从 ~/.nvm 按需加载 nvm（见 config/zsh/env.zsh），Neovim 装 LSP 也需要 node。
if [[ ! -s "$HOME/.nvm/nvm.sh" ]]; then
  log "安装 nvm $NVM_VERSION 和 Node LTS"
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
  # shellcheck disable=SC1091
  . "$HOME/.nvm/nvm.sh"
  nvm install --lts
  nvm alias default 'lts/*'
fi

# ---- 5. oh-my-zsh 和第三方插件 ----------------------------------------------------
# 仓库名（最后一段）就是插件名，要和 config/zsh/plugins.zsh 里 plugins=(...) 对得上。
OMZ_PLUGINS=(
  "zsh-users/zsh-completions"
  "Aloxaf/fzf-tab"
  "skywind3000/z.lua"
  "soimort/translate-shell"
  "lukechilds/zsh-better-npm-completion"
  "zsh-users/zsh-autosuggestions"
  "zsh-users/zsh-syntax-highlighting"
)

log "oh-my-zsh 和插件"
clone_or_update https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
for repo in "${OMZ_PLUGINS[@]}"; do
  clone_or_update "https://github.com/$repo.git" "$HOME/.oh-my-zsh/custom/plugins/${repo##*/}"
done

# ---- 6. Neovim -------------------------------------------------------------------
# AstroNvim 要求 Neovim >= 0.12。Debian/Ubuntu 仓库里的版本太旧，所以 Linux 上统一装
# GitHub Release 的最新稳定版到 ~/.local/opt/nvim（不需要 root）。Arch 和 macOS 用包管理器的版本。
NVIM_MIN="0.12.0"
TREE_SITTER_MIN="0.26.1"          # nvim-treesitter 编译语法解析器要求的最低版本

nvim_version() { # 当前 nvim 的版本号（不带 v），没装则输出空
  command -v nvim >/dev/null 2>&1 || return 0
  nvim --version | sed -n '1s/^NVIM v//p'
}

if [[ "$OS" == Linux ]]; then
  nvim_tag="$(github_latest_tag neovim/neovim || true)"
  [[ -n "$nvim_tag" ]] || die "取不到 Neovim 的最新版本号（GitHub API）"
  nvim_latest="${nvim_tag#v}"
  nvim_now="$(nvim_version)"

  # 需要装/升级的条件：已经有自己装的一份，或者现在没有（或版本太旧）的 nvim；
  # 并且自己装的那份不存在或不是最新。
  if { [[ -d "$LOCAL_OPT/nvim" ]] || [[ -z "$nvim_now" ]] || version_lt "$nvim_now" "$NVIM_MIN"; } &&
    { [[ ! -d "$LOCAL_OPT/nvim" ]] || version_lt "$nvim_now" "$nvim_latest"; }; then
    log "安装 Neovim $nvim_latest"
    case "$(uname -m)" in
      x86_64) nvim_arch=x86_64 ;;
      aarch64 | arm64) nvim_arch=arm64 ;;
      *) die "不支持的 CPU 架构：$(uname -m)" ;;
    esac
    TMP_DIR="$(mktemp -d)"
    curl -fsSL -o "$TMP_DIR/nvim.tar.gz" \
      "https://github.com/neovim/neovim/releases/download/$nvim_tag/nvim-linux-$nvim_arch.tar.gz"
    tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$TMP_DIR"
    rm -rf "$LOCAL_OPT/nvim" "$LOCAL_OPT/nvim.new"
    mv "$TMP_DIR/nvim-linux-$nvim_arch" "$LOCAL_OPT/nvim.new"
    mv "$LOCAL_OPT/nvim.new" "$LOCAL_OPT/nvim"
    ln -sfn "$LOCAL_OPT/nvim/bin/nvim" "$LOCAL_BIN/nvim"
    rm -rf "$TMP_DIR" && TMP_DIR=""
  fi
fi

command -v cc >/dev/null 2>&1 ||
  warn "找不到 C 编译器，Neovim 的语法高亮装不上（Debian/Ubuntu: build-essential，macOS: xcode-select --install）"

# Debian 仓库里的 tree-sitter 太旧，所以 Linux 上直接用 GitHub Release 里的预编译版本。
ts_now=""
command -v tree-sitter >/dev/null 2>&1 && ts_now="$(tree-sitter --version | awk '{print $2}')"
if [[ -z "$ts_now" ]] || version_lt "$ts_now" "$TREE_SITTER_MIN"; then
  if [[ "$OS" == Linux ]]; then
    log "安装 tree-sitter CLI（需要 >= $TREE_SITTER_MIN）"
    ts_tag="$(github_latest_tag tree-sitter/tree-sitter || true)"
    [[ -n "$ts_tag" ]] || die "取不到 tree-sitter 的最新版本号（GitHub API）"
    case "$(uname -m)" in
      x86_64) ts_arch=x64 ;;
      aarch64 | arm64) ts_arch=arm64 ;;
      *) die "不支持的 CPU 架构：$(uname -m)" ;;
    esac
    TMP_DIR="$(mktemp -d)"
    curl -fsSL -o "$TMP_DIR/tree-sitter.gz" \
      "https://github.com/tree-sitter/tree-sitter/releases/download/$ts_tag/tree-sitter-linux-$ts_arch.gz"
    gunzip -c "$TMP_DIR/tree-sitter.gz" > "$LOCAL_BIN/tree-sitter"
    chmod +x "$LOCAL_BIN/tree-sitter"
    rm -rf "$TMP_DIR" && TMP_DIR=""
  else
    warn "tree-sitter CLI 版本太低（需要 >= $TREE_SITTER_MIN），请手动升级，例如 brew install tree-sitter"
  fi
fi

# Go：Neovim 的 Go 语言支持（gopls、delve 等）是用 `go install` 装的，需要 Go 工具链。
# macOS 和 Arch 用包管理器的 go（见第 1 步）。Debian/Ubuntu 仓库里的版本偏旧，
# 所以在 Debian/Ubuntu 上直接装官方最新稳定版到 /usr/local/go，版本号和校验和都取自官方接口。
GO_MIRRORS=("https://go.dev" "https://golang.google.cn") # 后者是 Go 官方的国内镜像

# go_latest <镜像地址> <amd64|arm64>：输出 "<版本> <sha256>"，取不到时返回非零
go_latest() {
  local base=$1 arch=$2
  local tag
  tag="$(curl -fsSL -m 30 "$base/VERSION?m=text" | head -n 1 | tr -d '\r')"
  [[ -n "$tag" ]] || return 1
  curl -fsSL -m 60 "$base/dl/?mode=json" | tr ',' '\n' |
    awk -v f="$tag.linux-$arch.tar.gz" -v t="$tag" '
      $0 ~ "\"filename\": *\"" f "\"" { found = 1 }
      found && /"sha256":/ { sub(/.*"sha256": *"/, ""); sub(/".*/, ""); print t, $0; exit }'
}

if [[ "$OS" == Linux && ( "$ID" == debian || "$ID" == ubuntu ) ]]; then
  case "$(uname -m)" in
    x86_64) go_arch=amd64 ;;
    aarch64 | arm64) go_arch=arm64 ;;
    *) die "不支持的 CPU 架构：$(uname -m)" ;;
  esac
  go_info=""
  for go_base in "${GO_MIRRORS[@]}"; do
    go_info="$(go_latest "$go_base" "$go_arch" || true)"
    [[ -n "$go_info" ]] && break
  done
  [[ -n "$go_info" ]] || die "取不到 Go 的最新版本号（go.dev 和 golang.google.cn 都访问不了）"
  go_tag="${go_info%% *}"
  go_sha="${go_info##* }"
  # 只升级自己装的那份：/usr/local/go 里的版本不是最新时重装
  if [[ "$(head -n 1 /usr/local/go/VERSION 2>/dev/null || true)" != "$go_tag" ]]; then
    log "安装 Go $go_tag"
    TMP_DIR="$(mktemp -d)"
    curl -fsSL -o "$TMP_DIR/go.tar.gz" "$go_base/dl/$go_tag.linux-$go_arch.tar.gz"
    printf '%s  %s\n' "$go_sha" "$TMP_DIR/go.tar.gz" | sha256sum -c --quiet - || die "Go 压缩包的 sha256 对不上"
    $SUDO rm -rf /usr/local/go
    $SUDO tar -C /usr/local -xzf "$TMP_DIR/go.tar.gz"
    rm -rf "$TMP_DIR" && TMP_DIR=""
    # /usr/local/bin 在所有系统上都在 PATH 里，这样不依赖 shell 配置也能用 go
    for go_bin in go gofmt; do
      $SUDO ln -sfn "/usr/local/go/bin/$go_bin" "/usr/local/bin/$go_bin"
    done
  fi
fi

# ---- 7. tmux（>= 3.6）和插件管理器 --------------------------------------------------
# tmux 3.5a 会把 Neovim 启动时的一个查询（DECRQSS）当成 sixel 图像，在窗格左上角
# 显示 "SIXEL IMAGE (1x1)"（tmux issue 4488，3.6 修复）。Debian/Ubuntu 自带的版本偏旧，
# 所以版本不够时从 backports 装；backports 优先级低，只有这里用 -t 指定的包才从那里装。
TMUX_MIN="3.6"
tmux_now=""
command -v tmux >/dev/null 2>&1 && tmux_now="$(tmux -V | awk '{print $2}')"
if [[ ( "$ID" == debian || "$ID" == ubuntu ) ]] && { [[ -z "$tmux_now" ]] || version_lt "$tmux_now" "$TMUX_MIN"; }; then
  # shellcheck disable=SC1091
  codename="$(. /etc/os-release && echo "${VERSION_CODENAME:-}")"
  if [[ -n "$codename" ]]; then
    apt_repo="http://deb.debian.org/debian"
    [[ "$ID" == ubuntu ]] && apt_repo="http://archive.ubuntu.com/ubuntu"
    apt_list="/etc/apt/sources.list.d/${codename}-backports.list"
    if [[ ! -e "$apt_list" && ! -e "${apt_list%.list}.sources" ]]; then
      echo "deb $apt_repo $codename-backports main" | $SUDO tee "$apt_list" >/dev/null
      $SUDO apt-get update --quiet
    fi
    log "从 backports 安装 tmux（需要 >= $TMUX_MIN，当前 ${tmux_now:-未安装}）"
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -t "$codename-backports" tmux
    tmux_now="$(tmux -V | awk '{print $2}')"
    version_lt "$tmux_now" "$TMUX_MIN" &&
      warn "backports 里也没有 >= $TMUX_MIN 的 tmux（现在是 $tmux_now），在 tmux 里打开 Neovim 时左上角会出现 SIXEL IMAGE (1x1)"
  fi
fi

# .tmux.conf 用 TPM 管理插件
if [[ ! -d "$HOME/.tmux/plugins/tpm/.git" ]]; then
  log "克隆 tmux 插件管理器 TPM"
  clone_or_update https://github.com/tmux-plugins/tpm.git "$HOME/.tmux/plugins/tpm"
fi

# ---- 8. 建立符号链接 --------------------------------------------------------------
# 仓库布局：
#   zshrc                   -> ~/.zshrc
#   tmux.conf               -> ~/.tmux.conf
#   config/                 -> ~/.config/（config/ 作为 Stow 包逐文件链接）
#     starship.toml         -> ~/.config/starship.toml
#     zsh/env.zsh           -> ~/.config/zsh/env.zsh
#     herdr/config.toml     -> ~/.config/herdr/config.toml
#     nvim/init.lua         -> ~/.config/nvim/init.lua
# 已经存在的同名文件（不是指向本仓库的链接）会先备份成 <名字>.bak.<时间>。

# ~/.config/nvim 以前是单独的 astronvim_config 仓库。整个目录挪开备份，
# 不然里面残留的 .git 会让 Neovim 的配置目录看起来还是一个 git 仓库。
if [[ -d "$XDG_CONFIG_HOME/nvim/.git" ]]; then
  nvim_old="$XDG_CONFIG_HOME/nvim.bak.$(date +%Y%m%d%H%M%S)"
  log "备份旧的 Neovim 配置仓库：$nvim_old"
  mv "$XDG_CONFIG_HOME/nvim" "$nvim_old"
fi

backup_target() {
  local target=$1
  if [[ -e "$target" || -L "$target" ]]; then
    case "$(readlink -f "$target")" in
      "$DOTFILES"/*) ;; # 已经是指向本仓库的链接
      *) mv "$target" "$target.bak.$(date +%Y%m%d%H%M%S)" ;;
    esac
  fi
}

link_home_file() { # link_home_file <源文件> <目标路径>
  backup_target "$2"
  mkdir -p -- "$(dirname -- "$2")"
  ln -sfn "$1" "$2"
}

backup_config_targets() {
  local rel
  (cd "$DOTFILES/config" && find . \( -type f -o -type l \) -print) |
    while IFS= read -r rel; do
      rel="${rel#./}"
      backup_target "$XDG_CONFIG_HOME/$rel"
    done
}

backup_config_targets
link_home_file "$DOTFILES/zshrc" "$HOME/.zshrc"
link_home_file "$DOTFILES/tmux.conf" "$HOME/.tmux.conf"
log "建立符号链接：zshrc、tmux.conf -> $HOME，config/ -> $XDG_CONFIG_HOME"
mkdir -p "$XDG_CONFIG_HOME"
stow --no-folding --restow --dir="$DOTFILES" --target="$XDG_CONFIG_HOME" config

# ---- 9. 默认 shell 改成 zsh --------------------------------------------------------
zsh_path="$(command -v zsh || true)"
if [[ -n "$zsh_path" && "$SHELL" != */zsh ]]; then
  if [[ -t 0 ]]; then
    log "把默认 shell 改成 zsh（需要输入登录密码）"
    grep -qx "$zsh_path" /etc/shells || echo "$zsh_path" | $SUDO tee -a /etc/shells >/dev/null
    chsh -s "$zsh_path" || warn "修改默认 shell 失败，请手动运行：chsh -s $zsh_path"
  else
    warn "默认 shell 还不是 zsh，请手动运行：chsh -s $zsh_path"
  fi
fi

log "完成"
echo "接下来："
echo "  1. 重新打开终端，或者运行 exec zsh"
echo "  2. 运行一次 nvim，它会自动安装插件、LSP 和语法解析器，第一次比较久"
echo "  3. 用 tmux 的话，进去后按 Ctrl-S 再按 I 安装 tmux 插件"
echo "  4. 用 herdr 的话，装好后运行 herdr config check 检查配置；改完配置运行 herdr server reload-config"
