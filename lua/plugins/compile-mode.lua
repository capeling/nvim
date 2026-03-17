return {
    "ej-shafran/compile-mode.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
    },
    config = function()
        ---@type CompileModeOpts
        vim.g.compile_mode = {
            input_word_completion = true,
            default_command = "",
        }

        vim.keymap.set("n", "<leader>R", ":below Compile<CR>")
        vim.keymap.set("n", "<leader>r", ":below Recompile<CR>")
    end
}
