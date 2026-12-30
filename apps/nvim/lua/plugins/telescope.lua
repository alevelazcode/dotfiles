-- Fuzzy finding (NvChad defines the core <leader>f* maps)
-- Extensions load on first use through require("telescope").extensions.<name>
return {
  {
    "nvim-telescope/telescope.nvim",
    opts = {
      defaults = {
        path_display = { "smart" },
      },
      pickers = {
        keymaps = {
          show_plug = false,
          layout_strategy = "vertical",
          layout_config = {
            vertical = { width = 0.9, height = 0.9, preview_height = 0.4, mirror = true },
          },
          sorting_strategy = "ascending",
        },
      },
    },
    keys = {
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Find keymaps" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
      { "<leader>fr", "<cmd>Telescope resume<cr>", desc = "Resume last picker" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Document symbols" },
      { "<leader>fS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Workspace symbols" },
      {
        "<leader>fd",
        function()
          local dir = vim.fn.input("Directory: ", vim.uv.cwd() .. "/", "dir")
          if dir ~= "" then
            require("telescope.builtin").find_files { prompt_title = "Find Files (" .. dir .. ")", cwd = dir }
          end
        end,
        desc = "Find files in directory",
      },
    },
  },

  {
    "nvim-telescope/telescope-file-browser.nvim",
    dependencies = "nvim-telescope/telescope.nvim",
    keys = {
      {
        "<leader>fB",
        function()
          require("telescope").extensions.file_browser.file_browser { path = vim.fn.expand "%:p:h", select_buffer = true }
        end,
        desc = "File browser (buffer dir)",
      },
    },
  },

  {
    "debugloop/telescope-undo.nvim",
    dependencies = "nvim-telescope/telescope.nvim",
    keys = {
      {
        "<leader>u",
        function()
          require("telescope").extensions.undo.undo()
        end,
        desc = "Undo history",
      },
    },
  },
}
