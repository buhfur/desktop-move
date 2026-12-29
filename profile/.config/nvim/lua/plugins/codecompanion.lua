
return {
  {
    "olimorris/codecompanion.nvim",
    version = "^19.0.0",

    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },

    opts = {
      interactions = {
        chat = {
          adapter = {
            name = "ollama",
            model = "qwen2.5-coder:14b",
          },
        },

        inline = {
          adapter = {
            name = "ollama",
            model = "qwen2.5-coder:14b",
          },
        },
      },

      adapters = {
        http = {
          ollama = function()
            return require("codecompanion.adapters").extend(
              "ollama",
              {
                env = {
                  url = "http://127.0.0.1:11434",
                },

                schema = {
                  model = {
                    default = "qwen2.5-coder:14b",
                  },

                  num_ctx = {
                    default = 8192,
                  },

                  temperature = {
                    default = 0.2,
                  },
                },
              }
            )
          end,
        },
      },
    },

    keys = {
      {
        "<leader>ac",
        "<cmd>CodeCompanionChat Toggle<cr>",
        mode = { "n", "v" },
        desc = "AI: Toggle Chat",
      },

      {
        "<leader>aa",
        "<cmd>CodeCompanionActions<cr>",
        mode = { "n", "v" },
        desc = "AI: Actions",
      },

      {
        "<leader>ae",
        "<cmd>CodeCompanionChat Add<cr>",
        mode = "v",
        desc = "AI: Add Selection to Chat",
      },

      {
        "<leader>ai",
        ":CodeCompanion ",
        mode = { "n", "v" },
        desc = "AI: Inline Edit",
      },
    },
  },
}
