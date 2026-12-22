local M = {
  -- "kndndrj/nvim-dbee",
  "isseii10/nvim-dbee",
  -- 本家への PR #238 (ポップアップの修正) に Neovim 0.13 対応を足したブランチ。本家に両方入ったら戻す
  branch = "fix/nvim-0.13",
  dependencies = {
    "MunifTanjim/nui.nvim",
    -- setup は dbee 本体を require するので、M.config の最後で呼ぶ
    { "MattiasMTS/cmp-dbee", dependencies = { "hrsh7th/nvim-cmp" } },
  },
  build = function()
    -- Install tries to automatically detect the install method.
    -- if it fails, try calling it with one of these parameters:
    --    "curl", "wget", "bitsadmin", "go"
    require("dbee").install()
  end,
  filetypes = { "sql" },
  cmd = "Dbee",
}

function M.config()
  local dbee = require "dbee"
  local s = require "dbee.sources"
  dbee.setup {
    sources = {
      s.EnvSource:new "DBEE_CONNECTIONS",
      s.FileSource:new(vim.fn.stdpath "cache" .. "/dbee/persistence.json"),
    },
    result = {
      page_size = 500,
      focus_result = true,
    },
    window_layout = require("dbee.layouts").Default:new {
      drawer_width = 40, -- default 40
      result_height = 30, -- default 20
      call_log_height = 20, -- default 20
    },
    editor = {
      mappings = {
        -- Ctrl+Enter でクエリ実行（DataGrip/TablePlus風）
        { key = "<C-CR>", mode = "n", action = "run_under_cursor" },
        { key = "<C-CR>", mode = "v", action = "run_selection" },
      },
    },
  }

  require("cmp-dbee").setup {}
end

-- dbee起動時はbufferlineを非表示にする
vim.api.nvim_create_autocmd("FileType", {
  pattern = "dbee",
  callback = function()
    vim.cmd "setlocal showtabline=0" -- タブラインを非表示
  end,
})

return M
