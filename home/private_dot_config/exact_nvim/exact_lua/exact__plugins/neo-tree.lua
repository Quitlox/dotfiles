-- +---------------------------------------------------------+
-- | nvim-neo-tree/neo-tree.nvim: File Explorer              |
-- +---------------------------------------------------------+

local ignore_ft = {
    "edgy",
    "help",
    "Neogit",
    "NeogitStatus",
    "neotest-summary",
    "neo-tree",
    "neo-tree-popup",
    "no-neck-pain",
    "notify",
    "Outline",
    "qf",
    "terminal",
    "trouble",
}

--+- Signs --------------------------------------------------+
-- If you want icons for diagnostic errors, you'll need to define them somewhere:
vim.fn.sign_define("DiagnosticSignError", { text = " ", texthl = "DiagnosticSignError" })
vim.fn.sign_define("DiagnosticSignWarn", { text = " ", texthl = "DiagnosticSignWarn" })
vim.fn.sign_define("DiagnosticSignInfo", { text = " ", texthl = "DiagnosticSignInfo" })
vim.fn.sign_define("DiagnosticSignHint", { text = " ", texthl = "DiagnosticSignHint" })

--+- Keymaps ------------------------------------------------+
vim.keymap.set("n", "<leader>lf", "<cmd>Neotree position=left source=filesystem reveal=true<cr>", { noremap = true, silent = true, desc = "Locate File" })
vim.keymap.set("n", "<leader>oe", "<cmd>Neotree position=left source=filesystem reveal=false toggle=true<cr>", { noremap = true, silent = true, desc = "Open Explorer" })

--+- Components ---------------------------------------------+
-- Do NOT use `default_component_configs.container.left_padding` for the gap
-- after the icon. neo-tree's merge_content() folds that padding into
-- `left_width` and then passes it to truncate_layer_keep_left() as the "already
-- covered by a higher-zindex layer" skip count, so every name too long for the
-- window silently loses its first character(s): test_foo.cpp -> est_foo.cpp.
-- Widening the icon buys the same column without going through that path.
local common_components = require("neo-tree.sources.common.components")
local extra_components = {
    icon = function(config, node, state)
        local icon = common_components.icon(config, node, state)
        icon.text = icon.text .. " " -- extra padding after the icon
        return icon
    end,
}

--+- Setup --------------------------------------------------+
local events = require("neo-tree.events")
require("neo-tree").setup({
    open_files_do_not_replace_types = ignore_ft,
    enable_diagnostics = false,

    event_handlers = {
        -- NOTE: I this still needed with edgy.nvim?
        -- {
        --     event = "neo_tree_window_after_open",
        --     handler = function(arg)
        --         vim.cmd([[wincmd =|]])
        --     end,
        -- },
        {
            event = events.VIM_DIR_CHANGED,
            handler = function()
                require("neo-tree.sources.manager").dir_changed("git_status")
            end,
        },
        {
            event = events.FILE_MOVED,
            handler = function(data)
                Snacks.rename.on_rename_file(data.source, data.destination)
            end,
        },
        {
            event = events.FILE_RENAMED,
            handler = function(data)
                Snacks.rename.on_rename_file(data.source, data.destination)
            end,
        },
    },

    window = {
        mappings = {
            ["<cr>"] = { "open", silent = true, noremap = true },
            ["o"] = { "open_with_window_picker", silent = true, nowait = true },
            ["<esc>"] = "revert_preview",
            ["b"] = { "open_vsplit", nowait = true },
            ["v"] = { "open_split", nowait = true },
            ["s"] = "noop",
            ["S"] = "noop",
        },
    },

    filesystem = {
        -- time the current file is changed while the tree is open.
        group_empty_dirs = true,
        filtered_items = {
            hide_dotfiles = false,
            hide_gitignored = true,
        },
        components = vim.tbl_extend("force", extra_components, {
            -- name = function(config, node, state)
            --     local highlight = config.highlight or highlights.FILE_NAME
            --     if node.type == "directory" then highlight = highlights.DIRECTORY_NAME end
            --     if node:get_depth() == 1 then
            --         highlight = highlights.ROOT_NAME
            --     else
            --         if config.use_git_status_colors == nil or config.use_git_status_colors then
            --             local git_status = state.components.git_status({}, node, state)
            --             if git_status and git_status.highlight then highlight = git_status.highlight end
            --         end
            --     end
            --     return {
            --         text = node.name,
            --         highlight = highlight,
            --     }
            -- end,
        }),
    },

    buffers = {
        components = extra_components,
    },

    git_status = {
        components = extra_components,
    },

    git_status = {
        window = {
            mappings = {
                ["gP"] = "git_commit_and_push",
                ["gg"] = "noop",
            },
        },
    },

    document_symbols = {
        follow_cursor = false,
        window = {
            mappings = {
                ["<cr>"] = "jump_to_symbol",
                ["o"] = "toggle_node",
                ["i"] = "jump_to_symbol",
                ["A"] = "noop",
                ["d"] = "noop",
                ["y"] = "noop",
                ["x"] = "noop",
                ["p"] = "noop",
                ["c"] = "noop",
                ["m"] = "noop",
                ["a"] = "noop",
                ["/"] = "filter",
                ["f"] = "filter_on_submit",
            },
        },

        kinds = {
            Unknown = { icon = "? ", hl = "" },
            Root = { icon = " ", hl = "NeoTreeRootName" },
            File = { icon = " ", hl = "Tag" },
            Module = { icon = " ", hl = "Exception" },
            Namespace = { icon = "󰌗 ", hl = "Include" },
            Package = { icon = "󰏖 ", hl = "Label" },
            Class = { icon = "󰌗 ", hl = "Include" },
            Method = { icon = " ", hl = "Function" },
            Property = { icon = "󰆧 ", hl = "@property" },
            Field = { icon = " ", hl = "@field" },
            Constructor = { icon = " ", hl = "@constructor" },
            Enum = { icon = "󰒻 ", hl = "@number" },
            Interface = { icon = " ", hl = "Type" },
            Function = { icon = "󰊕 ", hl = "Function" },
            Variable = { icon = " ", hl = "@variable" },
            Constant = { icon = " ", hl = "Constant" },
            String = { icon = "󰀬 ", hl = "String" },
            Number = { icon = "󰎠 ", hl = "Number" },
            Boolean = { icon = " ", hl = "Boolean" },
            Array = { icon = "󰅪 ", hl = "Type" },
            Object = { icon = "󰅩 ", hl = "Type" },
            Key = { icon = "󰌋 ", hl = "" },
            Null = { icon = " ", hl = "Constant" },
            EnumMember = { icon = " ", hl = "Number" },
            Struct = { icon = "󰌗 ", hl = "Type" },
            Event = { icon = " ", hl = "Constant" },
            Operator = { icon = "󰆕 ", hl = "Operator" },
            TypeParameter = { icon = "󰊄 ", hl = "Type" },

            -- ccls
            -- TypeAlias = { icon = ' ', hl = 'Type' },
            -- Parameter = { icon = ' ', hl = '@parameter' },
            -- StaticMethod = { icon = '󰠄 ', hl = 'Function' },
            -- Macro = { icon = ' ', hl = 'Macro' },
        },
    },

    sources = {
        "filesystem",
        "buffers",
        "git_status",
        -- "document_symbols",
    },

    source_selector = {
        winbar = true,
        statusline = false,
        sources = {
            {
                source = "filesystem",
                display_name = " 󰉓  Files ",
            },
            {
                source = "buffers",
                display_name = "   Buffers ",
            },
            {
                source = "git_status",
                display_name = " 󰊢  Git ",
            },
            -- {
            --     source = "document_symbols",
            --     display_name = "  Outline ",
            -- },
        },
    },
})

--+- Integration: Gitsigns ----------------------------------+
-- Neo-tree refreshes git status on fugitive's `FugitiveChanged`, but not when
-- gitsigns (un)stages hunks.
vim.api.nvim_create_autocmd("User", {
    pattern = "GitSignsChanged",
    callback = function()
        events.fire_event(events.GIT_EVENT)
    end,
})

-- +---------------------------------------------------------+
-- | s1n7ax/nvim-window-picker                               |
-- +---------------------------------------------------------+

require("window-picker").setup({
    options = { hint = "floating-big-letter" },
    filter_rules = {
        include_current_win = false,
        autoselect_one = true,
        -- filter using buffer options
        bo = {
            -- if the file type is one of following, the window will be ignored
            filetype = ignore_ft,
            -- if the buffer type is one of following, the window will be ignored
            buftype = { "terminal", "quickfix" },
        },
    },
})
