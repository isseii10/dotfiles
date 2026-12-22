local M = {
  "RRethy/vim-illuminate",
  event = "VeryLazy",
}

function M.config()
  require("illuminate").configure {
    filetypes_denylist = {
      "mason",
      "DressingInput",
      "qf",
      "snacks_dashboard",
      "lazy",
      "netrw",
      "snacks_terminal",
      "DressingSelect",
      "TelescopePrompt",
    },
  }
end

return M
