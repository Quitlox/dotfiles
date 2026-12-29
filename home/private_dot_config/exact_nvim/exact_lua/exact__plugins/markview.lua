-- +---------------------------------------------------------+
-- | OXY2DEV/markview.nvim: Markdown Render in Neovim        |
-- +---------------------------------------------------------+

local presets = require("markview.presets")
local filetypes = { "markdown", "codecompanion" }

-- markview's default callbacks set `vim.wo[win].conceallevel = 3` (and `concealcursor`).
-- Like `:set`, that also overwrites the *global* value, so every window opened afterwards
-- inherits conceallevel=3 -- which hides VimTeX's conceal chars (≤, ∈, ...) completely in
-- .tex buffers. Run the defaults against a `vim.wo` proxy that writes `:setlocal` instead.
local vim_wo = vim.wo
local local_wo = setmetatable({}, {
    __index = function(_, win)
        return vim_wo[win][0]
    end,
})
local callbacks = {}
for name, fn in pairs(require("markview.spec").default.preview.callbacks) do
    callbacks[name] = function(...)
        vim.wo = local_wo
        local ok, err = pcall(fn, ...)
        vim.wo = vim_wo
        if not ok then
            error(err)
        end
    end
end

require("markview").setup({
    preview = {
        callbacks = callbacks,
        filetypes = filetypes,
        icon_provider = "mini",

        modes = { "n", "no", "c" },
        hybrid_modes = { "n" },
        linewise_hybrid_mode = true,

        headings = { shift_width = 0 },
    },
    markdown = {
        block_quotes = {
            -- Continue the quote border on soft-wrapped lines (opt-in; not a spec default)
            wrap = true,
        },
        list_items = {
            -- Indent soft-wrapped list text to align under the item (opt-in; not a spec default)
            wrap = true,
            -- Make sure bulletpoints / checklists are actually indented when wrapping is on
            shift_width = 4,
            -- Make sure bulletpoints / checklists are actually indented when wrapping is on
            indent_size = 4,
            -- Use the standard bullet for "-" bullets instead of the default "●"
            marker_minus = { text = "•" },
        },
    },
    latex = {
        -- TODO: If these work well, I should contribute them to the main repo (in lua/markview/spec.lua)
        -- Map textsf command to use the same rendering as mathsf
        -- This adds support for \textsf{...} in text mode
        commands = {
            -- Simple textsf implementation that styles text without brackets
            ["textsf"] = {
                condition = function(item)
                    return #item.args == 1
                end,

                -- Hide the command
                on_command = {
                    conceal = "",
                },

                -- Handle the arguments
                on_args = {
                    {
                        -- Get the content
                        on_content = function(item)
                            -- Get just the content without braces
                            local text = item.args[1].text
                            local content = text:sub(2, #text - 1)

                            -- Set highlight for the content
                            return {
                                hl = "MarkviewSpecial",
                            }
                        end,

                        -- Handle opening brace
                        on_before = function(item)
                            return {
                                conceal = "",
                            }
                        end,

                        -- Handle closing brace
                        on_after = function(item)
                            return {
                                conceal = "",
                            }
                        end,
                    },
                },
            },
            -- Long space before "mod"
            ["mod"] = {
                condition = function(item)
                    return #item.args == 1
                end,
                on_command = {
                    conceal = "",
                    virt_text_pos = "inline",
                    virt_text = { { "   mod ", "@keyword.function" } },
                    hl_mode = "combine",
                },
                on_args = {
                    {
                        on_before = function(item)
                            return {
                                end_col = item.range[2] + 1,
                                virt_text_pos = "overlay",
                                virt_text = { { "(", "@punctuation.bracket" } },
                                hl_mode = "combine",
                            }
                        end,
                        after_offset = function(range)
                            return { range[1], range[2], range[3], range[4] - 1 }
                        end,
                        on_after = function(item)
                            return {
                                end_col = item.range[4],
                                virt_text_pos = "overlay",
                                virt_text = { { ")", "@punctuation.bracket" } },
                                hl_mode = "combine",
                            }
                        end,
                    },
                },
            },

            -- Short space before "mod"
            ["bmod"] = {
                condition = function(item)
                    return true
                end,
                on_command = {
                    conceal = "",
                    virt_text_pos = "inline",
                    virt_text = { { " mod ", "@keyword.function" } },
                    hl_mode = "combine",
                },
            },

            -- (mod ...) format
            ["pmod"] = {
                condition = function(item)
                    return #item.args == 1
                end,
                on_command = {
                    conceal = "",
                },
                on_args = {
                    {
                        on_before = function(item)
                            return {
                                end_col = item.range[2] + 1,
                                conceal = "",
                                virt_text_pos = "inline",
                                virt_text = { { " (mod ", "@keyword.function" } },
                                hl_mode = "combine",
                            }
                        end,
                        after_offset = function(range)
                            return { range[1], range[2], range[3], range[4] - 1 }
                        end,
                        on_after = function(item)
                            return {
                                end_col = item.range[4],
                                conceal = "",
                                virt_text_pos = "inline",
                                virt_text = { { ")", "@punctuation.bracket" } },
                                hl_mode = "combine",
                            }
                        end,
                    },
                },
            },
        },
    },
})

-- Load the checkboxes module.
require("markview.extras.checkboxes").setup()
vim.keymap.set("n", "X", ":Checkbox toggle<cr>", { desc = "Toggle Checkbox" })

vim.g.markview_preview_enabled = vim.g.markview_preview_enabled ~= false

Snacks.toggle
    .new({
        name = "Markview Preview",
        get = function()
            return vim.g.markview_preview_enabled
        end,
        set = function(state)
            vim.g.markview_preview_enabled = state

            if state then
                vim.cmd("Markview Enable")
            else
                vim.cmd("Markview Disable")
            end
        end,
    })
    :map("yom")

--+- Keymap: Override Descriptions --------------------------+
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "markdown", "codecompanion" },
    callback = function()
        -- Overwrite description of markview
        vim.keymap.set("n", "gx", "<cmd>Markview Open<cr>", { desc = "Open Link", buffer = 0 })
    end,
})
