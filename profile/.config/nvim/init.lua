-- ~/.config/nvim/init.lua
-- Converted from the supplied .vimrc

-----------------------------------------------------------
-- Leader / basic options
-----------------------------------------------------------

vim.g.mapleader = ";"
vim.g.maplocalleader = ";"

local opt = vim.opt

vim.cmd("syntax enable")

opt.showmatch = true

opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.autoindent = true
opt.smartindent = true
opt.smarttab = true
opt.expandtab = true

opt.autoread = true

opt.breakindent = true
opt.breakindentopt = "shift:2"

opt.infercase = true
opt.wildmenu = true
opt.wildmode = "full"

opt.relativenumber = true
opt.number = true
opt.hlsearch = true
opt.ruler = true

opt.termguicolors = true

-----------------------------------------------------------
-- Highlighting
-----------------------------------------------------------

vim.cmd.colorscheme("sage")

-----------------------------------------------------------
-- Keymaps
-----------------------------------------------------------

local map = vim.keymap.set

vim.keymap.set("n", "<C-j>", "<CR>", { noremap = true, silent = true })
vim.keymap.set("i", "<C-j>", "<CR>", { noremap = true, silent = true })
vim.keymap.set("v", "<C-j>", "<CR>", { noremap = true, silent = true })

map("n", ";w", "<cmd>w<CR>", {
    silent = true,
    desc = "Save file",
})

map("n", "qq", "<cmd>wq<CR>", {
    silent = true,
    desc = "Save and quit",
})

map("n", "ZZ", "<cmd>q!<CR>", {
    silent = true,
    desc = "Force quit",
})

map("i", "jj", "<Esc>", {
    desc = "Exit insert mode",
})

map("n", "vc", function()
    vim.cmd("vsplit " .. vim.fn.stdpath("config") .. "/init.lua")
end, {
    desc = "Edit Neovim config",
})

map("n", "<CR>", "<cmd>nohlsearch<CR><Esc>", {
    silent = true,
    desc = "Clear search highlighting",
})

map("n", "<C-h>", "<cmd>tabprevious<CR>", {
    silent = true,
    desc = "Previous tab",
})

map("n", "<C-l>", "<cmd>tabnext<CR>", {
    silent = true,
    desc = "Next tab",
})

-----------------------------------------------------------
-- Compile / run current file
-----------------------------------------------------------

local function shellescape(value)
    return vim.fn.shellescape(value)
end

local function run_in_terminal(command)
    vim.cmd("write")
    vim.cmd("botright 15split")
    vim.cmd("terminal " .. command)
    vim.cmd("startinsert")
end

local function compile_run()
    local file = vim.fn.expand("%:p")
    local root = vim.fn.expand("%:p:r")
    local dir = vim.fn.expand("%:p:h")
    local basename = vim.fn.expand("%:t:r")
    local filetype = vim.bo.filetype

    if file == "" then
        vim.notify("No file is currently open", vim.log.levels.WARN)
        return
    end

    local commands = {
        c = string.format(
            "gcc -g %s -o %s && time %s",
            shellescape(file),
            shellescape(root),
            shellescape(root)
        ),

        cpp = string.format(
            "g++ %s -o %s && time %s",
            shellescape(file),
            shellescape(root),
            shellescape(root)
        ),

        java = string.format(
            "time java -cp %s %s",
            shellescape(dir),
            shellescape(basename)
        ),

        sh = string.format(
            "time bash %s",
            shellescape(file)
        ),

        python = string.format(
            "time python3 %s",
            shellescape(file)
        ),

        go = string.format(
            "go build %s && time go run %s",
            shellescape(file),
            shellescape(file)
        ),

        lua = string.format(
            "time lua %s",
            shellescape(file)
        ),
    }

    if filetype == "html" then
        vim.fn.jobstart({ "firefox", file }, {
            detach = true,
        })
        return
    end

    if filetype == "markdown" then
        local temp = vim.fn.tempname() .. ".html"

        local command = string.format(
            "pandoc %s -f markdown -t html -o %s && firefox %s",
            shellescape(file),
            shellescape(temp),
            shellescape(temp)
        )

        run_in_terminal(command)
        return
    end

    local command = commands[filetype]

    if not command then
        vim.notify(
            "No compile/run command configured for filetype: " .. filetype,
            vim.log.levels.WARN
        )
        return
    end

    run_in_terminal(command)
end

vim.api.nvim_create_user_command("CompileRun", compile_run, {
    desc = "Compile/run current file",
})

map("n", "cp", "<cmd>CompileRun<CR>", {
    desc = "Compile/run current file",
})

-----------------------------------------------------------
-- lazy.nvim bootstrap
-----------------------------------------------------------

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    vim.notify("Run desktop-move's full installer to restore the pinned plugins.")
    return
end

vim.opt.rtp:prepend(lazypath)

-----------------------------------------------------------
-- Plugins
-----------------------------------------------------------

require("lazy").setup({
    { import = "plugins" },

    -------------------------------------------------------
    -- CSS color preview
    -- Replacement for vim-css-color
    -------------------------------------------------------

    {
        "catgoose/nvim-colorizer.lua",
        event = "BufReadPre",
        opts = {},
    },

    -------------------------------------------------------
    -- Comments
    -- Replacement for vim-commentary
    -------------------------------------------------------

    {
        "numToStr/Comment.nvim",
        opts = {},
    },

    -------------------------------------------------------
    -- Snippets
    -- Replacement for vim-snippets/javascript-snippets
    -------------------------------------------------------

    {
        "L3MON4D3/LuaSnip",

        dependencies = {
            "rafamadriz/friendly-snippets",
        },

        config = function()
            local luasnip = require("luasnip")

            require("luasnip.loaders.from_vscode").lazy_load()

            map({ "i", "s" }, "<C-k>", function()
                if luasnip.expand_or_jumpable() then
                    luasnip.expand_or_jump()
                end
            end, {
                silent = true,
                desc = "Expand/jump snippet",
            })

            map({ "i", "s" }, "<C-j>", function()
                if luasnip.jumpable(-1) then
                    luasnip.jump(-1)
                end
            end, {
                silent = true,
                desc = "Previous snippet field",
            })
        end,
    },

    -------------------------------------------------------
    -- Auto-closing pairs
    -- Replaces pear-tree and smart-pairs
    -------------------------------------------------------

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },

    -------------------------------------------------------
    -- Ranger integration
    -------------------------------------------------------

    {
        "kelly-lin/ranger.nvim",

        config = function()
            require("ranger-nvim").setup({
                replace_netrw = false,
            })

            map("n", "tt", function()
                require("ranger-nvim").open(true)
            end, {
                desc = "Open Ranger",
            })
        end,
    },
})

-----------------------------------------------------------
-- Reload files modified outside Neovim
-----------------------------------------------------------

vim.api.nvim_create_autocmd({
    "FocusGained",
    "BufEnter",
    "CursorHold",
    "CursorHoldI",
}, {
    command = "checktime",
})

-----------------------------------------------------------
-- Highlight yanked text
-----------------------------------------------------------

vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.highlight.on_yank({
            timeout = 150,
        })
    end,
})

vim.keymap.set("i", "<C-j>", "<CR>", {
    noremap = true,
    silent = true,
})

if vim.fn.executable("node") == 1 then
    vim.g.node_host_prog = vim.fn.exepath("node")
end
