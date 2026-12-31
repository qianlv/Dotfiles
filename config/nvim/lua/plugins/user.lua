-- cspell: disable
-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- You can also add or configure plugins by creating files in this `plugins/` folder
-- Here are some examples:

-- Treat `.rest` files as HTTP files for rest.nvim
vim.filetype.add {
  extension = {
    rest = "http",
  },
}

---@type LazySpec
return {

  -- {
  --   "keaising/im-select.nvim",
  --   config = function()
  --     require("im_select").setup {
  --       default_im_select = "1033",
  --       default_command = "/mnt/c/im-select.exe",
  --     }
  --   end,
  -- },

  { "akinsho/git-conflict.nvim", version = "*", config = true },
}
