# Neovim 配置

基于 [AstroNvim](https://github.com/AstroNvim/AstroNvim) v7 的用户配置，需要 Neovim >= 0.12。

它是 Dotfiles 仓库的 `config/nvim/` 配置，由 GNU Stow 链接到 `~/.config/nvim`。要改请改仓库里的原件：`~/Dotfiles/config/nvim/`。

| 文件 | 作用 |
| --- | --- |
| `init.lua` | 引导 lazy.nvim，不用改 |
| `lua/lazy_setup.lua` | lazy.nvim 和 AstroNvim 的入口：AstroNvim 的版本、leader 键 |
| `lua/community.lua` | 启用的 [astrocommunity](https://github.com/AstroNvim/astrocommunity) 模块：语言包和小插件 |
| `lua/plugins/` | 自己的插件配置：键位和选项（`astrocore.lua`）、LSP（`astrolsp.lua`）、补全、配色等 |
| `lua/polish.lua` | 最后执行的环境相关设置，目前是 WSL 剪贴板 |
| `lazy-lock.json` | 插件版本锁。`:AstroUpdate` 之后会变，要一起提交 |

更新插件用 `:AstroUpdate`。
