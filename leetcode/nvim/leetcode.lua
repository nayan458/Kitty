return {
  "kawre/leetcode.nvim",
  build = ":TSUpdate html",
  lazy = false,
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
  },
  opts = {
    -- change to "leetcode.com" if you don't use the China domain
    lang = "python3",

    -- directory where solutions/problems are cached
    storage = {
      home = vim.fn.stdpath("data") .. "/leetcode",
      cache = vim.fn.stdpath("cache") .. "/leetcode",
    },

    cn = { enabled = false },

    console = {
      open_on_runcode = true,
    },

    picker = { provider = "telescope" },
  },
}
