--+- Setup --------------------------------------------------+
require("neotest").setup({
    adapters = {
        require("neotest-python")({
            dap = { justMyCode = true },
            args = { "--log-level", "DEBUG", "--log-cli-level", "DEBUG", "-v" },
            runner = "pytest",
            -- pytest_discover_instances = true,
            python = function()
                -- If no venv-selector, manually check if '.venv/bin/python' exists
                if vim.fn.filereadable(".venv/bin/python") == 1 then
                    return ".venv/bin/python"
                end

                return "python"
            end,
        }),
        require("rustaceanvim.neotest"),
        require("neotest-ctest").setup({
            -- The default only accepts the "foo_test.cpp" naming scheme;
            -- also accept the "test_foo.cpp" scheme, and headers holding
            -- shared test suites (e.g. TEST_CASE_TEMPLATE_DEFINE in
            -- "foo_tests.hpp", instantiated from multiple sources).
            is_test_file = function(file_path)
                local ext = vim.fn.fnamemodify(file_path, ":e")
                if not vim.tbl_contains({ "cpp", "cc", "cxx", "hpp", "h" }, ext) then
                    return false
                end
                local name = vim.fn.fnamemodify(file_path, ":t:r")
                return vim.endswith(name, "_test")
                    or vim.endswith(name, "_tests")
                    or vim.startswith(name, "test_")
            end,
        }),
    },
    log_level = vim.log.levels.WARN,
    summary = {
        -- NOTE: for edgy.nvim integration
        open = "split",
        mappings = {
            stop = "x",
            jumpto = { "i", "<cr>" },
        },
    },
    floating = {
        max_width = 0.99,
    },
    quickfix = {
        enabled = false,
    },
})

--+- Keymaps ------------------------------------------------+
require("which-key").add({ { "<leader>t", group = "Test" } })
-- stylua: ignore start
vim.keymap.set("n", "<leader>tr", function() require("neotest").run.run() end, { noremap = true, desc = "Test Run" })
vim.keymap.set("n", "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, { noremap = true, desc = "Test File" })
vim.keymap.set("n", "<leader>tx", function() require("neotest").run.stop() end, { noremap = true, desc = "Test Stop" })
vim.keymap.set("n", "<leader>ta", function() require("neotest").run.attach() end, { noremap = true, desc = "Test Attach" })
vim.keymap.set("n", "<leader>to", function() require("neotest").output.open({ enter = true }) end, { noremap = true, desc = "Test Output" })
vim.keymap.set("n", "<leader>ts", function() require("neotest").summary.toggle() end, { noremap = true, desc = "Test Summary toggle" })
vim.keymap.set("n", "<leader>lt", function() require("neotest").summary.open() end, { noremap = true, desc = "Locate Test" })

vim.keymap.set("n", "[T", function() require("neotest").jump.prev({ status = "failed" }) end, { noremap = true, desc = "Prev Failed Test" })
vim.keymap.set("n", "]T", function() require("neotest").jump.next({ status = "failed" }) end, { noremap = true, desc = "Next Failed Test" })
vim.keymap.set("n", "[t", function() require("neotest").jump.prev() end, { noremap = true, desc = "Prev Test" })
vim.keymap.set("n", "]t", function() require("neotest").jump.next() end, { noremap = true, desc = "Next Test" })
-- stylua: ignore end

--+- Keybindings: DAP ---------------------------------------+
-- stylua: ignore start
vim.keymap.set("n", "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, { noremap = true, desc = "Test Debug Nearest" })
vim.keymap.set("n", "<leader>tD", function() require("neotest").run.run(vim.fn.getcwd(0), { strategy = "dap" }) end, { noremap = true, desc = "Test Debug All" })
-- stylua: ignore end
