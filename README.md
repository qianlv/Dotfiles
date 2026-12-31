# Dotfiles

[zsh](zsh/)、[tmux](tmux/)、[herdr](herdr/)、[Neovim](nvim/) 的配置，外加一些模板和笔记。用 [GNU Stow](https://www.gnu.org/software/stow/) 把配置链接到主目录，改仓库里的原件就等于改了正在生效的配置。

## 安装

```sh
git clone git@github.com:qianlv/Dotfiles.git ~/Dotfiles
~/Dotfiles/bootstrap.sh
```

`bootstrap.sh` 可以重复运行，已经装好的会跳过。它按顺序做这些事：

1. 用系统的包管理器安装 zsh、tmux、fzf、Starship、Stow，以及 Neovim 需要的编译工具、Go 等
2. 生成 `en_US.UTF-8` locale（Linux）
3. 需要的话安装 nvm 和 Node LTS
4. 克隆或更新 oh-my-zsh 和第三方插件
5. 安装最新稳定版 Neovim（Linux）、tree-sitter CLI 和 Go（Debian/Ubuntu）
6. 需要的话把 tmux 升级到 3.6 以上（Debian/Ubuntu，从 backports 安装；3.5a 在打开 Neovim 时会在左上角显示 `SIXEL IMAGE (1x1)`），并克隆 TPM 到 `~/.tmux/plugins/tpm`
7. 用 Stow 建立 `zsh/`、`tmux/`、`herdr/`、`nvim/` 的符号链接。已有的同名文件会先备份成 `<名字>.bak.<时间>`；如果 `~/.config/nvim` 还是以前单独的 `astronvim_config` 仓库，整个目录会备份成 `nvim.bak.<时间>`
8. 把默认 shell 改成 zsh

**已实测：Debian 13（WSL2）。** macOS（Homebrew）和 Arch 的软件包列表写好了，但还没有在真机上跑过，出错请对照脚本里的列表手动安装。

安装过程需要能访问 GitHub。

装完之后：

- 重新打开终端，或者 `exec zsh`
- 运行一次 `nvim`，它会自动安装插件、LSP 和语法解析器，第一次比较久
- 用 tmux 的话，进去后按 `Ctrl-S` 再按 `I` 安装 tmux 插件
- 用 herdr 的话，先装好 herdr（见 <https://herdr.dev>），再运行 `herdr config check` 检查配置；改了配置后运行 `herdr server reload-config`

## 目录结构

| 路径 | 说明 |
| --- | --- |
| `bootstrap.sh` | 一键安装 |
| `zsh/` | zsh 配置（Stow 包） |
| `zsh/.zshrc` | 入口：加载 oh-my-zsh，再依次加载模块 |
| `zsh/.config/zsh/*.zsh` | 模块：插件、环境变量、选项、别名、函数、快捷键、操作系统相关设置 |
| `zsh/.config/starship.toml` | 提示符 |
| `tmux/.tmux.conf` | tmux 配置（Stow 包，保留作回退） |
| `herdr/.config/herdr/config.toml` | herdr 配置（Stow 包），快捷键从 tmux 配置迁移而来 |
| `nvim/.config/nvim/` | Neovim 配置，AstroNvim v7（Stow 包），详见其中的 [README](nvim/.config/nvim/README.md) |
| `templates/clangd/` | `.clang-format`、`.clang-tidy`，需要时拷贝到项目根目录 |
| `windows/` | Windows 侧的配置，不参与 Stow，手动复制 |
| `docs/software.md` | 软件清单和常用命令笔记 |

## zsh

- **框架**：[oh-my-zsh](https://ohmyz.sh/)。自带插件直接在 `plugins.zsh` 里列出来
- **第三方插件**：由 `bootstrap.sh` 克隆到 `~/.oh-my-zsh/custom/plugins/`，不走插件管理器
- **提示符**：[Starship](https://starship.rs/)，配置在 `zsh/.config/starship.toml`，三个系统共用
- **nvm**：按需加载。默认版本的 node 直接在 PATH 里，敲 `nvm` 时才加载 nvm 本身

加减第三方插件要改两处：`zsh/.config/zsh/plugins.zsh` 里的 `plugins=(...)`，以及 `bootstrap.sh` 里的 `OMZ_PLUGINS`，然后重新运行 `bootstrap.sh`。

本机专用的设置写到 `~/.config/zsh/local.zsh`，这个文件不进 git，存在就会被加载。

在某个包里新增文件后要重新建立链接：

```sh
stow --no-folding --restow --dir="$HOME/Dotfiles" --target="$HOME" zsh tmux herdr nvim
```

## 更新

```sh
~/Dotfiles/bootstrap.sh   # 更新 oh-my-zsh、插件、Neovim
```

Neovim 的插件在 Neovim 里用 `:AstroUpdate` 更新，更新后记得提交 `nvim/.config/nvim/lazy-lock.json`。

## Windows

`windows/` 下的两个文件手动复制到位：

| 文件 | 目标位置 |
| --- | --- |
| `windows/windows-terminal/settings.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\local_state\settings.json` |
| `windows/powershell/Microsoft.PowerShell_profile.ps1` | PowerShell 的 `$PROFILE` |

PowerShell 配置里已经在用 Starship。把 `%USERPROFILE%\.config\starship.toml` 复制成仓库里的 `zsh/.config/starship.toml`，提示符就和 WSL、macOS 一致了。
