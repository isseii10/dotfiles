local M = {
  "luukvbaal/statuscol.nvim",
  event = { "BufRead" },
}

function M.config()
  local builtin = require "statuscol.builtin"
  require("statuscol").setup {
    setopt = true,
    relculright = true,
    segments = {
      { text = { builtin.foldfunc, " " }, click = "v:lua.ScFa", hl = "Comment" },
      { text = { "%s" }, click = "v:lua.ScSa" },
      { text = { builtin.lnumfunc, " " }, click = "v:lua.ScLa" },
    },
  }
end

return M
