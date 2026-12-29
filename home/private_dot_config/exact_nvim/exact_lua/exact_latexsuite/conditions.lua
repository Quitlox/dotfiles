-- +---------------------------------------------------------+
-- | LaTeX Suite: Context detection (text / math / code)     |
-- +---------------------------------------------------------+
-- Determines the context of the character right before the cursor, which is
-- the last character of a snippet trigger when a condition is evaluated.
--  - markdown: treesitter (`latex_block` in markdown_inline)
--  - tex:      vimtex syntax (`vimtex#syntax#in_mathzone`)

local make_condition = require("luasnip.extras.conditions").make_condition

local M = {}

---@class latexsuite.Context
---@field mode "text"|"math"|"code"
---@field block boolean Whether the math is display math ($$..$$, \[..\], equation, ...)

-- Macros whose argument is text, even when used inside math (LaTeX Suite behaviour)
local text_macros = {
    text = true,
    textrm = true,
    textup = true,
    textit = true,
    textbf = true,
    textsf = true,
    texttt = true,
    textnormal = true,
    mbox = true,
    hbox = true,
    fbox = true,
    framebox = true,
}

--- Whether the cursor is inside an unclosed text-macro group, e.g. `\text{foo|`
---@param math_before_cursor string
local function in_text_macro(math_before_cursor)
    local stack = {}
    local s = math_before_cursor
    for idx = 1, #s do
        local ch = s:sub(idx, idx)
        local escaped = idx > 1 and s:sub(idx - 1, idx - 1) == "\\"
        if ch == "{" and not escaped then
            local macro = s:sub(1, idx - 1):match("\\(%a+)%s*$")
            table.insert(stack, macro ~= nil and text_macros[macro] == true)
        elseif ch == "}" and not escaped then
            table.remove(stack)
        end
    end
    for _, is_text in ipairs(stack) do
        if is_text then
            return true
        end
    end
    return false
end

local code_nodes = {
    fenced_code_block = true,
    indented_code_block = true,
    code_span = true,
    html_block = true,
    minus_metadata = true,
    plus_metadata = true,
}

---@param root TSNode
local function contains(root, row, col)
    local sr, sc, er, ec = root:range()
    return (row > sr or (row == sr and col >= sc)) and (row < er or (row == er and col < ec))
end

---@return latexsuite.Context
local function markdown_context(buf, row, col)
    local ok, parser = pcall(vim.treesitter.get_parser, buf, "markdown", { error = false })
    if not ok or not parser then
        return { mode = "text", block = false }
    end
    parser:parse({ row, row + 1 })

    -- Code blocks (fenced/indented/frontmatter)
    for _, tree in pairs(parser:trees()) do
        local root = tree:root()
        if contains(root, row, col) then
            local node = root:named_descendant_for_range(row, col, row, col + 1)
            while node do
                if code_nodes[node:type()] then
                    return { mode = "code", block = false }
                end
                node = node:parent()
            end
        end
    end

    local inline = parser:children()["markdown_inline"]
    if not inline then
        return { mode = "text", block = false }
    end

    for _, tree in pairs(inline:trees()) do
        local root = tree:root()
        if contains(root, row, col) then
            local node = root:named_descendant_for_range(row, col, row, col + 1)
            if node and node:type() == "latex_span_delimiter" then
                return { mode = "text", block = false }
            end
            while node do
                local type = node:type()
                if code_nodes[type] then
                    return { mode = "code", block = false }
                end
                if type == "latex_block" then
                    local delim = node:child(0)
                    local delim_text = delim and vim.treesitter.get_node_text(delim, buf) or "$"
                    local sr, sc = node:range()
                    local before = vim.api.nvim_buf_get_text(buf, sr, sc + #delim_text, row, col + 1, {})
                    if in_text_macro(table.concat(before, "\n")) then
                        return { mode = "text", block = false }
                    end
                    return { mode = "math", block = #delim_text >= 2 }
                end
                node = node:parent()
            end
        end
    end
    return { mode = "text", block = false }
end

local inline_zones = { texMathZoneTI = true, texMathZoneLI = true, texMathZoneEnsured = true }

---@return latexsuite.Context
local function tex_context(_, row, col)
    if vim.fn.exists("*vimtex#syntax#in_mathzone") == 0 then
        pcall(vim.fn["vimtex#syntax#in_mathzone"]) -- trigger autoload
        if vim.fn.exists("*vimtex#syntax#in_mathzone") == 0 then
            return { mode = "text", block = false }
        end
    end
    local lnum, cnum = row + 1, col + 1
    if vim.fn["vimtex#syntax#in_mathzone"](lnum, cnum) == 0 then
        return { mode = "text", block = false }
    end
    local stack = vim.fn["vimtex#syntax#stack"](lnum, cnum)
    for idx = #stack, 1, -1 do
        local group = stack[idx]
        if vim.startswith(group, "texMathZone") then
            return { mode = "math", block = not inline_zones[group] }
        end
    end
    return { mode = "math", block = true }
end

local cache = { key = nil, value = nil }

--- Context of the character before the cursor
---@return latexsuite.Context
function M.get()
    local buf = vim.api.nvim_get_current_buf()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col = cursor[1] - 1, math.max(cursor[2] - 1, 0)

    local key = table.concat({ buf, vim.b[buf].changedtick, row, col }, ":")
    if cache.key == key then
        return cache.value
    end

    local value
    local ft = vim.bo[buf].filetype
    if ft == "tex" or ft == "plaintex" then
        value = tex_context(buf, row, col)
    else
        value = markdown_context(buf, row, col)
    end
    cache.key, cache.value = key, value
    return value
end

-- +- Conditions ---------------------------------------------+

M.text = make_condition(function()
    return M.get().mode == "text"
end)
M.math = make_condition(function()
    return M.get().mode == "math"
end)
M.block_math = make_condition(function()
    local ctx = M.get()
    return ctx.mode == "math" and ctx.block
end)
M.inline_math = make_condition(function()
    local ctx = M.get()
    return ctx.mode == "math" and not ctx.block
end)

-- LaTeX Suite `wordDelimiters` setting
M.word_delimiters = "., +-\n\t:;!?\\/{}[]()=~$"

--- `w` option: the trigger must be preceded by a word delimiter (or start of line)
M.word_boundary = make_condition(function(line_to_cursor, matched_trigger)
    local before = line_to_cursor:sub(1, #line_to_cursor - #matched_trigger)
    return before == "" or M.word_delimiters:find(before:sub(-1), 1, true) ~= nil
end)

--- The trigger is not part of a command that is being typed by hand,
--- e.g. `\sum` stays `\sum` instead of expanding `sum` to `\\sum`
M.not_in_command = make_condition(function(line_to_cursor, matched_trigger)
    if not matched_trigger:match("^%a+$") then
        return true
    end
    local before = line_to_cursor:sub(1, #line_to_cursor - #matched_trigger)
    -- An even number of backslashes is a line break (`\\`), not a command
    local backslashes = before:match("(\\+)%a*$")
    return backslashes == nil or #backslashes % 2 == 0
end)

--- The trigger does not continue a word, e.g. `and` does not expand in `rand`
M.not_mid_word = make_condition(function(line_to_cursor, matched_trigger)
    local before = line_to_cursor:sub(1, #line_to_cursor - #matched_trigger)
    return before:match("%a$") == nil
end)

-- Remember where the last snippet expansion left the cursor
vim.api.nvim_create_autocmd("User", {
    pattern = "LuasnipPreExpand",
    group = vim.api.nvim_create_augroup("latexsuite_after_snippet", {}),
    callback = function()
        vim.schedule(function()
            vim.b.latexsuite_last_expand = vim.api.nvim_win_get_cursor(0)
        end)
    end,
})

--- The text before the last typed character was inserted by a snippet, i.e. the command in front
--- of the cursor was not typed by hand: `@a` + `b` becomes `\alpha b`, but `\num` stays `\num`
M.after_snippet = make_condition(function()
    local last = vim.b.latexsuite_last_expand
    local cursor = vim.api.nvim_win_get_cursor(0)
    return last ~= nil and last[1] == cursor[1] and last[2] == cursor[2] - 1
end)

--- `v` option: a selection was stored with `store_selection_keys`
M.has_selection = make_condition(function()
    return vim.b.LUASNIP_SELECT_RAW ~= nil
end)

return M
