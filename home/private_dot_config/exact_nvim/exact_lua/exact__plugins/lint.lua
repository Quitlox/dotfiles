-- +---------------------------------------------------------+
-- | mfussenegger/nvim-lint: Linting                         |
-- +---------------------------------------------------------+

require("lint").linters_by_ft = {
    -- Major Languages
    python = { "pylint", "mypy", "codespell" },
    -- No "clippy": rust-analyzer already runs clippy on save (rustaceanvim `enable_clippy`). nvim-lint never reads the
    -- stderr of stdout-parsed linters, so a `cargo clippy` that needs to build prints enough "Compiling ..." lines to fill
    -- the pipe, blocks forever while holding the build-dir lock, and makes every later cargo invocation wait on it.
    rust = { "codespell" },
    cpp = { "clangtidy" },

    -- Web Development
    javascript = { "eslint_d", "codespell" },
    typescript = { "eslint_d", "codespell" },
    svelte = { "eslint_d", "codespell" },

    -- Minor Languages
    ansible = { "ansible_lint", "codespell" },
    bash = { "shellcheck", "codespell" },
    go = { "golangcilint" },
    toml = { "tombi" },
}

--+- Auto Save ----------------------------------------------+
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("MyLintOnAutoSave", { clear = true }),
    callback = function(event)
        local ft = vim.api.nvim_get_option_value("filetype", { buf = event.buf })

        -- Performance: Disable linting on InsertLeave for python files due to slow performance
        if event == "InsertLeave" and ft ~= "python" then
            return
        end

        -- Default is to lint on all events
        require("lint").try_lint(nil, { ignore_errors = true })
    end,
})

--+- Support: Check Installation Status ------------------------+
local blacklist = { "pylint", "mypy" }
local checked_filetypes = {}

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("MyLintCheckInstallation", { clear = true }),
    callback = function(event)
        local lint = require("lint")
        local ft = vim.bo[event.buf].filetype

        -- Skip if we've already checked this filetype
        if checked_filetypes[ft] then
            return
        end

        -- Mark this filetype as checked
        checked_filetypes[ft] = true

        if not lint.linters_by_ft[ft] then
            return
        end

        local missing_linters = {}
        for _, linter_name in ipairs(lint.linters_by_ft[ft]) do
            if not vim.tbl_contains(blacklist, linter_name) then
                local linter = lint.linters[linter_name]

                -- Some linters may be functions that need to be called
                if type(linter) == "function" then
                    linter = linter()
                end

                -- If linter exists and has a command
                if linter and linter.cmd then
                    -- cmd may be a string or a function returning a string
                    local cmd = linter.cmd
                    if type(cmd) == "function" then
                        cmd = cmd()
                    end

                    if type(cmd) == "string" and vim.fn.executable(cmd) == 0 then
                        table.insert(missing_linters, { name = linter_name, cmd = cmd })
                    end
                end
            end
        end

        -- Notify user about missing linters
        if #missing_linters > 0 then
            local message = "Missing linters for " .. ft .. ":\n"
            for _, linter in ipairs(missing_linters) do
                message = message .. "  - " .. linter.name .. ": " .. linter.cmd .. "\n"
            end
            vim.notify(message, vim.log.levels.WARN)
        end
    end,
})
