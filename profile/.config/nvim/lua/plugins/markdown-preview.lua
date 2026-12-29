return {

    {
        "sammaji/markdown-preview.nvim",
        lazy = false,
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        ft = { "markdown" },
        opts = {},
        keys = {
            { "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown Preview", ft = "markdown" },
        },

    },

    {
        "MeanderingProgrammer/render-markdown.nvim",
        lazy = false,
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons"},
        ft = { "markdown" }, -- Lazy-loads only when opening markdown files
    },
    {
        'blackhat-7/vellum.nvim',
        lazy = false,
        ft = 'markdown',
        keys = { { '<leader>mp', '<cmd>Vellum<cr>', desc = 'Markdown preview' } },
        opts = {},
    }

}
