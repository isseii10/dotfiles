local M = {
  "mason-org/mason.nvim",
  dependencies = {
    "neovim/nvim-lspconfig",
    "mason-org/mason-lspconfig.nvim",
    "WhoIsSethDaniel/mason-tool-installer.nvim",
  },
  event = "VimEnter", -- VimEnterより遅いとmason_tool_installerのensure_installedが機能しない(https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim/issues/39)
}

function M.config()
  local mason = require "mason"
  local mason_lspconfig = require "mason-lspconfig"
  local mason_tool_installer = require "mason-tool-installer"

  -- enable mason and configure icons
  mason.setup {
    ui = {
      icons = {
        package_installed = "✓",
        package_pending = "➜",
        package_uninstalled = "✗",
      },
      border = "rounded",
    },
  }

  -- language servers
  local servers = {
    "lua_ls",
    "gopls",
    "ts_ls",
    "jsonls",
    "yamlls",
    "html",
    "cssls",
    "tailwindcss",
    "pyright",
    "markdown_oxide", -- markdown
    "bashls",
    "prismals",
    "buf_ls",
    "tombi", -- toml
    -- rust_analyzer (rustup) と clangd は mason で入れず、user.lsp で有効にする
  }
  mason_lspconfig.setup {
    ensure_installed = servers,
    -- true にすると、formatter として入れた stylua や消し忘れたサーバーまで有効になる
    automatic_enable = servers,
  }

  -- linters and formatters and etc.
  mason_tool_installer.setup {
    ensure_installed = {
      -- lua
      "stylua", -- lua formatter

      -- go
      "golangci-lint", -- linter
      "goimports", -- formatter
      "delve", -- debugger

      -- rust
      -- "rustfmt", -- rustupでインストールするので不要

      -- typescript
      "eslint_d",
      "prettier", -- formatter

      -- python
      -- "pylint", -- miseで入れたpythonに合わせる
      "isort", -- python formatter
      "black", -- python formatter

      "shfmt",
      "yamlfmt", -- yaml

      -- c/cpp
      "clang-format",
      "cpplint",
    },
    run_on_start = true,
  }
end

return M
