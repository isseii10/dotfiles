local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

keymap("n", "<Space>", "", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Better escape
keymap("i", "jj", "<ESC>", opts)
keymap("i", "jk", "<ESC>", opts)

-- Better window navigation
keymap("n", "<c-h>", "<C-w>h", opts)
keymap("n", "<c-j>", "<C-w>j", opts)
keymap("n", "<c-k>", "<C-w>k", opts)
keymap("n", "<c-l>", "<C-w>l", opts)

keymap("n", "n", "nzz", opts)
keymap("n", "N", "Nzz", opts)
keymap("n", "*", "*zz", opts)
keymap("n", "#", "#zz", opts)
keymap("n", "g*", "g*zz", opts)
keymap("n", "g#", "g#zz", opts)

-- Stay in indent mode
keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)

-- don't overwrite yank when pasting in visual mode
keymap("x", "p", [["_dP]])

-- more good
keymap({ "n", "o", "x" }, "<s-h>", "^", opts)
keymap({ "n", "o", "x" }, "<s-l>", "g_", opts)
keymap({ "n", "o", "x" }, "<s-j>", "10j", opts)
keymap({ "n", "o", "x" }, "<s-k>", "10k", opts)

-- tailwind bearable to work with
keymap({ "n", "x" }, "j", "gj", opts)
keymap({ "n", "x" }, "k", "gk", opts)

keymap({ "o", "x" }, "i<Space>", "iW", opts)

keymap("n", "i", function()
  if vim.fn.empty(vim.fn.getline ".") == 1 then
    return '"_cc'
  else
    return "i"
  end
end, { expr = true, silent = true, noremap = true })

keymap("n", "A", function()
  if vim.fn.empty(vim.fn.getline ".") == 1 then
    return '"_cc'
  else
    return "A"
  end
end, { expr = true, silent = true, noremap = true })

keymap("n", "<leader>q", function()
  -- dbeeを終了 (requireすると読み込まれてしまうので、使っているときだけ)
  if package.loaded.dbee then
    require("dbee").close()
  end
  -- 変更は保存して閉じる。保存できないとき (名前がない、読み取り専用など) だけ、どうするか聞く
  if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) ~= "" then
    pcall(vim.cmd.update)
  end
  vim.cmd "confirm q"
end, { silent = true, desc = "Save and quit" })
keymap("n", "<leader>w", "<cmd>w<CR>", { silent = true, desc = "Save" })
keymap("n", "<leader>h", "<cmd>nohlsearch<CR>", { silent = true, desc = "No hlsearch" })
keymap("n", "<leader>\\", "<cmd>vsplit<CR>", { silent = true, desc = "Split Vertical" })
keymap("n", "<leader>-", "<cmd>split<CR>", { silent = true, desc = "Split Horizontal" })

-- コメントのトグル (Neovim 標準の gc を使う)
keymap("n", "<leader>/", "gcc", { remap = true, desc = "Comment" })
keymap("x", "<leader>/", "gc", { remap = true, desc = "Comment" })

-- Terminal mode keymaps
vim.api.nvim_set_keymap("t", "<C-;>", "<C-\\><C-n>", opts) -- escape
vim.api.nvim_set_keymap("t", "<c-h>", "<C-\\><C-n><C-W>h", opts) -- win move
vim.api.nvim_set_keymap("t", "<c-j>", "<C-\\><C-n><C-W>j", opts)
vim.api.nvim_set_keymap("t", "<c-k>", "<C-\\><C-n><C-W>k", opts)
vim.api.nvim_set_keymap("t", "<c-l>", "<C-\\><C-n><C-W>l", opts)
