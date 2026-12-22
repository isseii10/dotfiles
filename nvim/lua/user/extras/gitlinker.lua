local M = {
  "linrongbin16/gitlinker.nvim",
  dependencies = { { "nvim-lua/plenary.nvim" } },
  event = { "BufReadPre", "BufNewFile" },
  cmd = "GitLink",
}

function M.config()
  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
  end
  map("<leader>gy", "<cmd>GitLink!<cr>", "Git link")
  map("<leader>gY", "<cmd>GitLink! blame<cr>", "Git link blame")

  require("gitlinker").setup {
    message = true,
    console_log = false,
  }
end

return M
