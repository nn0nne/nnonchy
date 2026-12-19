return {
  "ywsrock/nvim-md-preview",
  lazy = false, -- keep the commands available in every buffer (keys alone would lazy-load)
  build = ":MdPreviewInstall",
  config = function() require("md_preview").setup({}) end,
  keys = {
    { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown: preview" },
    { "<leader>md", "<cmd>MdPreviewDiff<cr>",         desc = "Markdown: Git diff" },
    {
      "<leader>me",
      function()
        vim.ui.select({ "pdf", "docx", "html", "epub" }, { prompt = "Export as" }, function(format)
          if format then vim.cmd("MdPreviewExport " .. format) end
        end)
      end,
      desc = "Markdown: export",
    },
  },
}
