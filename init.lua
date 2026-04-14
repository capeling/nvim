local o = vim.opt

o.number = true
o.relativenumber = true

o.tabstop = 4
o.shiftwidth = 4
o.autoindent = true
o.expandtab = true

o.ignorecase = true
o.smartcase = true

o.cursorline = true

o.clipboard = "unnamedplus"

o.updatetime = 50
o.scrolloff = 8

o.signcolumn = "yes"

vim.g.mapleader = " "

local build_blink = function(ev)
    vim.system({ 'cargo', 'build', '--release' }, { cwd = ev.data.path }):wait()
end

local build_telescope_fzf = function(ev)
    vim.system({ 'make' }, { cwd = ev.data.path }):wait()
end

-- PackChanged
vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == 'blink.cmp' then
            build_blink(ev)
        elseif name == 'telescope-fzf-native.nvim' then
            build_telescope_fzf(ev)
        elseif name == 'nvim-treesitter' and kind == 'update' then
            vim.cmd('TSUpdate'):wait()
        end
    end
})

vim.pack.add {
    -- Dependencies
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/nvim-tree/nvim-web-devicons',
    'https://github.com/rafamadriz/friendly-snippets',

    -- Colorschemes
    'https://github.com/catppuccin/nvim',

    -- mini.pairs
    'https://github.com/nvim-mini/mini.pairs',

    -- blink.cmp
    { src = 'https://github.com/Saghen/blink.cmp',     version = vim.version.range('*') },

    -- compile-mode.nvim
    'https://github.com/ej-shafran/compile-mode.nvim',

    -- nvim-lspconfig
    'https://github.com/neovim/nvim-lspconfig',

    -- telescope
    'https://github.com/nvim-telescope/telescope.nvim',
    'https://github.com/nvim-telescope/telescope-fzf-native.nvim',

    -- harpoon
    { src = 'https://github.com/ThePrimeagen/harpoon', version = 'harpoon2' },

    -- lualine
    'https://github.com/nvim-lualine/lualine.nvim',

    -- nvim-treesitter
    'https://github.com/nvim-treesitter/nvim-treesitter',

    -- wakatime
    'https://github.com/wakatime/vim-wakatime',

    -- oil.nvim
    'https://github.com/stevearc/oil.nvim',
}

require('config/lsp')

-- Colourscheme
vim.cmd.colorscheme 'catppuccin'

-- mini.pairs
require('mini.pairs').setup({
    mappings = {
        ['<'] = { action = 'closeopen', pair = '<>', neigh_pattern = '^[^\\]', register = { cr = false } },
    }
})

-- blink.cmp
local blink = require('blink.cmp')
blink.setup({
    fuzzy = { implementation = 'rust' },
    keymap = { preset = 'enter' },
    appearance = {
        nerd_font_variant = 'normal',
    },
})


-- Compile mode
---@type CompileModeOpts
vim.g.compile_mode = {
    input_word_completion = true,
    default_command = "",
}

vim.keymap.set("n", "<leader>R", ":below Compile<CR>")
vim.keymap.set("n", "<leader>r", ":below Recompile<CR>")

-- telescope
require('telescope').setup({})
require('telescope').load_extension('fzf')

local telescope_builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', telescope_builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', telescope_builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', telescope_builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', telescope_builtin.help_tags, { desc = 'Telescope help tags' })
vim.keymap.set('n', '<leader>fm', telescope_builtin.man_pages, { desc = 'Telescope man pages' })

-- harpoon

local conf = require('telescope.config').values
local themes = require('telescope.themes')

local function toggle_telescope(harpoon_files)
    local file_paths = {}
    for _, item in ipairs(harpoon_files.items) do
        table.insert(file_paths, item.value)
    end
    local opts = themes.get_ivy({
        promt_title = "Working List"
    })

    require("telescope.pickers").new(opts, {
        finder = require("telescope.finders").new_table({
            results = file_paths,
        }),
        previewer = conf.file_previewer(opts),
        sorter = conf.generic_sorter(opts),
    }):find()
end

local harpoon = require('harpoon')
vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end)
vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
vim.keymap.set("n", "<leader>fl", function() toggle_telescope(harpoon:list()) end,
    { desc = "Open harpoon window" })
vim.keymap.set("n", "<C-p>", function() harpoon:list():prev() end)
vim.keymap.set("n", "<C-n>", function() harpoon:list():next() end)

-- lualine
require('lualine').setup({
    theme = 'auto'
})

-- nvim-treesitter
local treesitter = require('nvim-treesitter')
treesitter.setup()
treesitter.install({
    'rust', 'c', 'cpp', 'python', 'lua'
})

-- oil.nvim
require('oil').setup()

vim.keymap.set("n", "<leader>cd", vim.cmd.Oil)

-- https://www.reddit.com/r/neovim/comments/1sezoxf/nvimtreesitter_auto_install_parsers/
vim.api.nvim_create_autocmd('FileType', {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        local available_langs = require('nvim-treesitter').get_available()
        local is_available = vim.tbl_contains(available_langs, lang)
        if is_available then
            local installed_langs = require('nvim-treesitter').get_installed()
            local installed = vim.tbl_contains(installed_langs, lang)
            if not installed then
                treesitter.install(lang):wait()
            end
            vim.treesitter.start()
            treesitter.indentexpr()
        end
    end,
})
