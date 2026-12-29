-- +---------------------------------------------------------+
-- | L3MON4D3/LuaSnip: Snippet Enginge                       |
-- +---------------------------------------------------------+

local filetype_functions = require("luasnip.extras.filetype_functions")
require("luasnip").setup({
    enable_autosnippets = true,
    -- Visual snippets: select text, press <Tab>, then type the trigger
    store_selection_keys = "<Tab>",
    -- Detect filetype of embedded languages (e.g. LaTeX math in markdown)
    ft_func = function(...)
        local ok, result = pcall(filetype_functions.from_cursor_pos, ...)
        if ok and not vim.tbl_isempty(result) then
            return result
        end
        return filetype_functions.from_filetype(...)
    end,
    load_ft_func = filetype_functions.extend_load_ft({
        markdown = { "tex", "latex", "latexsuite" },
        tex = { "latexsuite" },
    }),
})

-- LaTeX Suite snippets (luasnippets/latexsuite.lua) in markdown and LaTeX,
-- including LaTeX injected in markdown
for _, ft in ipairs({ "markdown", "markdown_inline", "latex", "tex" }) do
    require("luasnip").filetype_extend(ft, { "latexsuite" })
end

-- Load snippets
require("luasnip.loaders.from_vscode").lazy_load({ paths = { "./snippets" } })
require("luasnip.loaders.from_lua").lazy_load({ paths = { "./luasnippets" } })

-- Stop snippets session upon going to normal mode
vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "*",
    callback = function()
        if
            ((vim.v.event.old_mode == "s" and vim.v.event.new_mode == "n") or vim.v.event.old_mode == "i")
            and require("luasnip").session.current_nodes[vim.api.nvim_get_current_buf()]
            and not require("luasnip").session.jump_active
        then
            require("luasnip").unlink_current()
        end
    end,
})
