
return {
    -- OpenCode integration
    {
        "nickjvandyke/opencode.nvim",
        dependencies = {
            "folke/snacks.nvim",
        },
        config = function()
            vim.g.opencode_opts = {}

            -- Toggle OpenCode terminal inside Neovim
            vim.keymap.set("n", "<leader>ot", function()
                require("snacks.terminal").toggle("opencode", {
                    win = {
                        position = "right",
                        enter = true,
                        width = 0.40,
                    },
                })
            end, { desc = "OpenCode: Toggle terminal" })






            vim.keymap.set({ "n", "x" }, "<leader>oa", function()
                require("opencode").ask("@this: ")
            end, { desc = "OpenCode: Ask about selection" })

            vim.keymap.set({ "n", "x" }, "<leader>os", function()
                require("opencode").select()
            end, { desc = "OpenCode: Actions" })

            vim.keymap.set("n", "<leader>ob", function()
                require("opencode").ask("@buffer: ")
            end, { desc = "OpenCode: Ask about buffer" })
        end,
  },

  -- File picker and improved prompt input
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      input = { enabled = true },
      picker = { enabled = true },
      terminal = { enabled = true },
    },
  },

  -- Git changes inside source buffers
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },

  -- Multi-file Git diff viewer
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewFileHistory",
    },
    keys = {
      {
        "<leader>gd",
        "<cmd>DiffviewOpen<cr>",
        desc = "Git: Review all changes",
      },
      {
        "<leader>gh",
        "<cmd>DiffviewFileHistory %<cr>",
        desc = "Git: File history",
      },
    },
  },

  -- Compiler and LSP diagnostics
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      {
        "<leader>xx",
        "<cmd>Trouble diagnostics toggle<cr>",
        desc = "Diagnostics: All",
      },
      {
        "<leader>xb",
        "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
        desc = "Diagnostics: Current buffer",
      },
    },
  },

  -- Keybinding discovery
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- Better CodeCompanion chat rendering
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = {
      "markdown",
      "codecompanion",
      "codecompanion_chat_input",
    },
    opts = {},
  },
}
