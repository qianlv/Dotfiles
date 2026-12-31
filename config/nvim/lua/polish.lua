-- This will run last in the setup process and is a good place to configure
-- things like custom filetypes. This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here

vim.on_key(nil, vim.api.nvim_get_namespaces()["auto_hlsearch"])
-- Set up custom filetypes
-- vim.filetype.add {
--   extension = {
--     foo = "fooscript",
--   },
--   filename = {
--     ["Foofile"] = "fooscript",
--   },
--   pattern = {
--     ["~/%.config/foo/.*"] = "fooscript",
--   },
-- }

-- WSL：Neovim 不会自动识别 Windows 的剪贴板（见 :h clipboard-wsl），显式指定之后，
-- 在 tmux 里复制也能进 Windows 剪贴板。要求 Windows 的目录在 PATH 里（WSL 默认就有）。
if vim.fn.has "wsl" == 1 and vim.fn.executable "clip.exe" == 1 then
  local paste = [[powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))]]
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = { ["+"] = "clip.exe", ["*"] = "clip.exe" },
    paste = { ["+"] = paste, ["*"] = paste },
    cache_enabled = 0,
  }
end
