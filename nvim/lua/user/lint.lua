return {
  "mfussenegger/nvim-lint",
  -- linter (eslint_d など) は mason で入れている。mason が PATH に mason/bin を足す前に
  -- 最初のバッファで try_lint が走ると見つからずに失敗するので、先に mason を読み込む
  dependencies = { "mason-org/mason.nvim" },
  event = {
    "BufReadPre",
    "BufNewFile",
  },
  config = function()
    local lint = require "lint"

    lint.linters_by_ft = {
      javascript = { "eslint_d" },
      typescript = { "eslint_d" },
      javascriptreact = { "eslint_d" },
      typescriptreact = { "eslint_d" },
      python = { "pylint" }, -- pylintはmasonじゃなくてmiseで入れたpythonのpipで入れる
      go = { "golangcilint" },
      -- markdown = { "markdownlint" },
      c = { "cpplint" },
      cpp = { "cpplint" },
    }

    lint.linters.cpplint = vim.tbl_deep_extend("force", lint.linters.cpplint, {
      args = {
        "--filter=-legal/copyright",
        "--linelength=120",
      },
    })

    lint.linters.golangcilint = {
      cmd = "golangci-lint",
      args = { "run", "--out-format", "line-number" },
      stdin = false,
      ignore_exitcode = true,
      stream = "stdout",
      parser = require("lint.parser").from_errorformat("%f:%l:%c: %m", {
        source = "golangci-lint",
        severity = vim.diagnostic.severity.WARN,
      }),
    }

    local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = lint_augroup,
      callback = function()
        lint.try_lint()
      end,
    })
  end,
}
