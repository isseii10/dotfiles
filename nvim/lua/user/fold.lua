-- 標準機能での折りたたみと、左端の列 (折りたたみ・サイン・行番号)
local M = {}

vim.o.foldcolumn = "1"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldtext = "v:lua.require'user.fold'.foldtext()"
vim.o.fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:,foldinner: ]]
-- 行番号は右寄せ。折り返した行と、行番号を出さないウィンドウでは空にする
vim.o.statuscolumn = "%C %s%=%{v:virtnum != 0 || (!&nu && !&rnu) ? '' : &rnu && v:relnum ? v:relnum : v:lnum} "

local function has_treesitter_folds(bufnr)
  local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
  return lang and vim.treesitter.language.add(lang) and vim.treesitter.query.get(lang, "folds") ~= nil
end

-- treesitter で折りたためない filetype はインデントで折りたたむ
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = vim.api.nvim_create_augroup("user_fold", { clear = true }),
  callback = function(ev)
    if vim.api.nvim_win_get_buf(0) ~= ev.buf or vim.bo[ev.buf].buftype ~= "" or vim.wo.diff then
      return
    end
    local wo = vim.wo[0][0]
    if has_treesitter_folds(ev.buf) then
      wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      wo.foldmethod = "expr"
    else
      wo.foldmethod = "indent"
    end
  end,
})

-- 行の各バイトに当たる treesitter のハイライト
local function line_highlights(bufnr, row, len)
  local hls = {}
  local highlighter = vim.treesitter.highlighter.active[bufnr]
  if not highlighter then
    return hls
  end
  highlighter.tree:for_each_tree(function(tstree, ltree)
    local query = vim.treesitter.query.get(ltree:lang(), "highlights")
    if not query then
      return
    end
    for id, node in query:iter_captures(tstree:root(), bufnr, row, row + 1) do
      local name = query.captures[id]
      if not name:match "^_" and not name:match "spell$" and name ~= "conceal" then
        local srow, scol, erow, ecol = node:range()
        if srow <= row and erow >= row then
          for col = srow < row and 0 or scol, (erow > row and len or math.min(ecol, len)) - 1 do
            hls[col] = "@" .. name .. "." .. ltree:lang()
          end
        end
      end
    end
  end)
  return hls
end

-- 先頭行を色付きのまま出し、末尾に隠れた行数を足す
-- (foldtext = "" なら色は標準で付くが、折りたたんだ行には仮想テキストが出ず行数を足せない)
function M.foldtext()
  local first, last = vim.v.foldstart, vim.v.foldend
  local line = vim.fn.getline(first)
  local suffix = (" 󰡏 %d "):format(last - first)
  local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  local max_width = info.width - info.textoff - vim.fn.strdisplaywidth(suffix)
  local hls = line_highlights(vim.api.nvim_get_current_buf(), first - 1, #line)

  local chunks, width, col = {}, 0, 0
  for _, char in ipairs(vim.fn.split(line, "\\zs")) do
    local char_width = vim.fn.strdisplaywidth(char, width)
    if width + char_width > max_width then
      break
    end
    local text = char == "\t" and (" "):rep(char_width) or char
    local hl = hls[col] or "Normal"
    local prev = chunks[#chunks]
    if prev and prev[2] == hl then
      prev[1] = prev[1] .. text
    else
      chunks[#chunks + 1] = { text, hl }
    end
    width = width + char_width
    col = col + #char
  end
  chunks[#chunks + 1] = { suffix, "MoreMsg" }
  return chunks
end

return M
