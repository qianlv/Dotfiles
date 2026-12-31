---@type LazySpec
-- 只有 astroui.lua 里 colorscheme = 指定的那个（gruvbox-material）会在启动时加载。
-- 其余的按需加载：:colorscheme <名字> 切换过去时才加载，可用名字见各插件的 colors/ 目录，
-- 例如 onedark、onedark_vivid、onelight、dracula、hardhacker、everforest。
return {
  {
    "sainnhe/gruvbox-material",
    config = function()
      vim.g.gruvbox_material_foreground = "mix"
      vim.g.gruvbox_material_background = "medium"
      vim.g.gruvbox_material_better_performance = 1
      vim.g.gruvbox_material_ui_contrast = "high"
      vim.g.gruvbox_material_enable_bold = 1
      vim.g.gruvbox_material_enable_italic = 1
      vim.g.gruvbox_material_disable_italic_comment = 0
      vim.g.gruvbox_material_diagnostic_text_highlight = 1
      vim.g.gruvbox_material_diagnostic_line_highlight = 1
      vim.g.gruvbox_material_diagnostic_virtual_text = "colored"
    end,
  },

  {
    "olimorris/onedarkpro.nvim",
    lazy = true,
  },

  {
    "Mofiqul/dracula.nvim",
    name = "dracula",
    lazy = true,
    opts = function(_, opts)
      opts.italic_comments = true
      return opts
    end,
  },

  {
    "hardhackerlabs/theme-vim",
    name = "theme-vim",
    lazy = true,
  },

  {
    "sainnhe/everforest",
    lazy = true,
    priority = 1000,
    config = function()
      vim.g.everforest_enable_italic = true
      vim.g.everforest_background = "medium"
    end,
  },
}
