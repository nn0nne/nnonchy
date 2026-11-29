-- return {
--   "rose-pine/neovim",
--   name = "rose-pine",
--   config = function()
--     vim.cmd("colorscheme rose-pine-moon")
--   end
-- }

-- return {
--   "calind/selenized.nvim",
--   config = function()
--     vim.cmd("colorscheme selenized")
--   end
-- }

return {
  "miikanissi/modus-themes.nvim",
  config = function()
    require("modus-themes").setup({
      variants = {
        modus_operandi = "default",
        modus_vivendi = "default",
      }
    })
    vim.cmd("colorscheme modus")
  end
}
