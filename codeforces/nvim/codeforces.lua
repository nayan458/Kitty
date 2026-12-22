-- Thin wrapper around the `cf` CLI (cf-tool), since no mature Codeforces
-- nvim plugin exists (unlike kawre/leetcode.nvim). Runs cf-tool subcommands
-- in a terminal split and exposes them as :CF* commands + <leader>cf keymaps.
return {
  dir = vim.fn.stdpath("config"),
  name = "codeforces-tool",
  lazy = false,
  config = function()
    local function cf_term(cmd)
      vim.cmd("botright split | resize 15 | terminal " .. cmd)
      vim.cmd("startinsert")
    end

    vim.api.nvim_create_user_command("CFParse", function(opts)
      cf_term("cf parse " .. (opts.args or ""))
    end, { nargs = "?" })

    vim.api.nvim_create_user_command("CFGen", function(opts)
      local alias = opts.args ~= "" and opts.args or "java"
      cf_term("cf gen " .. alias)
    end, { nargs = "?" })

    vim.api.nvim_create_user_command("CFTest", function(opts)
      cf_term("cf test " .. (opts.args or ""))
    end, { nargs = "?" })

    vim.api.nvim_create_user_command("CFSubmit", function(opts)
      cf_term("cf submit " .. (opts.args or ""))
    end, { nargs = "?" })

    vim.api.nvim_create_user_command("CFRace", function(opts)
      cf_term("cf race " .. opts.args)
    end, { nargs = 1 })

    vim.api.nvim_create_user_command("CFWatch", function()
      cf_term("cf watch")
    end, {})

    local map = vim.keymap.set
    map("n", "<leader>cfp", "<cmd>CFParse<cr>", { desc = "Codeforces: parse samples" })
    map("n", "<leader>cfg", "<cmd>CFGen<cr>", { desc = "Codeforces: generate Java solution" })
    map("n", "<leader>cft", "<cmd>CFTest<cr>", { desc = "Codeforces: compile + test" })
    map("n", "<leader>cfs", "<cmd>CFSubmit<cr>", { desc = "Codeforces: submit solution" })
  end,
}
