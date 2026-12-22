local M = {
  "lewis6991/gitsigns.nvim",
  event = "BufReadPre",
  cmd = "Gitsigns",
}
M.config = function()
  local icons = require "user.icons"

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
  end
  map("<leader>gj", function() require("gitsigns").nav_hunk "next" end, "Next Hunk")
  map("<leader>gk", function() require("gitsigns").nav_hunk "prev" end, "Prev Hunk")
  map("<leader>gp", require("gitsigns").preview_hunk, "Preview Hunk")
  map("<leader>gr", require("gitsigns").reset_hunk, "Reset Hunk")
  map("<leader>gb", require("gitsigns").blame_line, "Blame")
  map("<leader>gR", require("gitsigns").reset_buffer, "Reset Buffer")
  -- stage 済みの hunk で押すと unstage になる (undo_stage_hunk は deprecated)
  map("<leader>gs", require("gitsigns").stage_hunk, "Stage / Unstage Hunk")
  map("<leader>gd", "<cmd>Gitsigns diffthis HEAD<cr>", "Git Diff")

  require("gitsigns").setup {
    signs = {
      add = {
        text = icons.ui.BoldLineMiddle,
      },
      change = {
        text = icons.ui.BoldLineDashedMiddle,
      },
      delete = {
        text = icons.ui.TriangleShortArrowRight,
      },
      topdelete = {
        text = icons.ui.TriangleShortArrowRight,
      },
      changedelete = {
        text = icons.ui.BoldLineMiddle,
      },
    },
    watch_gitdir = {
      interval = 1000,
      follow_files = true,
    },
    attach_to_untracked = true,
    current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
    update_debounce = 200,
    max_file_length = 40000,
    preview_config = {
      border = "rounded",
      style = "minimal",
      relative = "cursor",
      row = 0,
      col = 1,
    },
  }
end

return M
