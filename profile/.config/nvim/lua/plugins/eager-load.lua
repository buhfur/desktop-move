
-- Force selected plugins to load when Neovim starts.
-- lazy.nvim merges these specifications with existing ones.

local plugins = {
  "olimorris/codecompanion.nvim",
  "sindrets/diffview.nvim",
  "lewis6991/gitsigns.nvim",
  "windwp/nvim-autopairs",
  "catgoose/nvim-colorizer.lua",
  "nvim-treesitter/nvim-treesitter",
  "nvim-lua/plenary.nvim",
  "MeanderingProgrammer/render-markdown.nvim",
  "folke/trouble.nvim",
}

local specs = {}

for _, plugin in ipairs(plugins) do
  table.insert(specs, {
    plugin,
    lazy = false,
  })
end

return specs
