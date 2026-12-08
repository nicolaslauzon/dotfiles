return {
  "kcayme/md-view.nvim",
  ft = { "markdown" },
  cmd = { "MdView", "MdViewToggle", "MdViewList", "MdViewClose", "MdViewStop" },
  config = function()
    require("md-view").setup({
      port = 0,
      host = "127.0.0.1",
      browser = "firefox",
      debounce_ms = 300,
      auto_close = false,
      theme = { mode = "dark" },
      single_page = { enable = false },
    })
  end,
  keys = {
    {
      "<leader>m",
      "<cmd>MdView<cr>",
      desc = "Open Markdown Preview",
      ft = "markdown",
    },
  },
}
