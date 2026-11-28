return {
    "mfussenegger/nvim-lint",
    event = {
        "BufReadPre",
        "BufNewFile",
    },
    config = function()
        local lint = require("lint")

        lint.linters_by_ft = {
            javascript = { "oxlint" },
            typescript = { "oxlint" },
            javascriptreact = { "oxlint" },
            typescriptreact = { "oxlint" },
            astro = { "eslint" },
        }

        vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
            group = vim.api.nvim_create_augroup("Linting", { clear = true }),
            callback = function()
                lint.try_lint()
            end,
        })
    end,
}
