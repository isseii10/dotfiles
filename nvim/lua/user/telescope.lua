local M = {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build",
      -- build = "cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release --target install",
    },
    {
      "danielfalk/smart-open.nvim",
      branch = "0.2.x",
      dependencies = {
        {
          "kkharji/sqlite.lua",
          init = function()
            -- Nix環境ではNixストアのパスを環境変数経由で指定
            local sqlite_path = os.getenv "SQLITE_LIB_PATH"
            if sqlite_path then
              vim.g.sqlite_clib_path = sqlite_path
            end
          end,
        },
      },
    },
  },
  keys = {
    "<leader>bb",
    "<leader>fb",
    "<leader>fc",
    "<leader>ff",
    "<leader>fg",
    "<leader>fh",
    "<leader>fl",
    "<leader>fr",
    "<leader>fk",
    "<space>fj",
  },
}

function M.config()
  vim.api.nvim_set_hl(0, "TelescopeNormal", { bg = "none" })

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { silent = true, desc = desc })
  end
  map("<leader>bb", "<cmd>Telescope buffers previewer=false<cr>", "Find buffers")
  map("<leader>fb", "<cmd>Telescope current_buffer_fuzzy_find<CR>", "current buffer")
  map("<leader>fc", "<cmd>Telescope colorscheme<cr>", "Colorscheme")
  -- map("<leader>ff", "<cmd>Telescope find_files<cr>", "Find files")
  map(
    "<leader>ff",
    "<cmd>Telescope smart_open cwd_only=true theme=dropdown prompt_title=Find\\ Files<cr>",
    "Find Files (Smart Open)"
  )
  map("<leader>fg", "<cmd>Telescope live_grep<cr>", "Live Grep")
  map("<leader>fh", "<cmd>Telescope help_tags<cr>", "Help")
  map("<leader>fl", "<cmd>Telescope resume<cr>", "Last Search")
  map("<leader>fr", "<cmd>Telescope oldfiles<cr>", "Recent File")
  map("<leader>fk", "<cmd>Telescope keymaps<cr>", "Key Maps")
  map("<space>fj", function()
    local jumplist = vim.fn.getjumplist()
    require("telescope.builtin").jumplist {
      on_complete = {
        function(self)
          -- select current
          local n = #jumplist[1]
          if n ~= jumplist[2] then
            self:move_selection(jumplist[2] - #jumplist[1] + 1)
          end
        end,
      },
    }
  end, "Jumplists")

  local icons = require "user.icons"
  local actions = require "telescope.actions"
  local keymap = {
    i = {
      ["<C-n>"] = actions.cycle_history_next,
      ["<C-p>"] = actions.cycle_history_prev,

      ["<C-j>"] = actions.move_selection_next,
      ["<C-k>"] = actions.move_selection_previous,

      ["<C-s>"] = actions.select_horizontal,
      ["<C-v>"] = actions.select_vertical,
    },
    n = {
      ["<esc>"] = actions.close,
      ["q"] = actions.close,

      ["j"] = actions.move_selection_next,
      ["k"] = actions.move_selection_previous,

      ["\\"] = actions.select_vertical,
      ["-"] = actions.select_horizontal,
    },
  }
  require("telescope").setup {
    defaults = {
      prompt_prefix = icons.ui.Telescope .. " ",
      selection_caret = icons.ui.Forward .. " ",
      entry_prefix = "   ",
      initial_mode = "insert",
      selection_strategy = "reset",
      path_display = { "smart" },
      color_devicons = true,
      vimgrep_arguments = {
        "rg",
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--hidden",
        "--glob=!.git/",
      },

      mappings = keymap,
    },
    pickers = {
      live_grep = {
        theme = "dropdown",
      },

      grep_string = {
        theme = "dropdown",
      },

      jumplist = {
        theme = "dropdown",
      },

      find_files = {
        theme = "dropdown",
        previewer = false,
      },

      current_buffer_fuzzy_find = {
        theme = "dropdown",
      },

      buffers = {
        theme = "dropdown",
        previewer = false,
        initial_mode = "normal",
        mappings = {
          i = {
            ["<C-d>"] = actions.delete_buffer,
          },
          n = {
            ["dd"] = actions.delete_buffer,
          },
        },
      },

      planets = {
        show_pluto = true,
        show_moon = true,
      },

      colorscheme = {
        enable_preview = true,
      },

      lsp_references = {
        theme = "dropdown",
        initial_mode = "normal",
      },

      lsp_definitions = {
        theme = "dropdown",
        initial_mode = "normal",
      },

      lsp_declarations = {
        theme = "dropdown",
        initial_mode = "normal",
      },

      lsp_implementations = {
        theme = "dropdown",
        initial_mode = "normal",
      },
    },
    extensions = {
      fzf = {
        fuzzy = true, -- false will only do exact matching
        override_generic_sorter = true, -- override the generic sorter
        override_file_sorter = true, -- override the file sorter
        case_mode = "smart_case", -- or "ignore_case" or "respect_case"
      },
      smart_open = {
        match_algorithm = "fzf",
        disable_devicons = false,
      },
    },
  }

  require("telescope").load_extension "fzf"
  require("telescope").load_extension "smart_open"
end

return M
