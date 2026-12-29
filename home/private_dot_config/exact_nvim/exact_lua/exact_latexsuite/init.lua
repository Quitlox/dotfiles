-- +---------------------------------------------------------+
-- | LaTeX Suite: Helpers for porting Obsidian LaTeX Suite   |
-- +---------------------------------------------------------+
-- Small helpers that keep `luasnippets/latexsuite.lua` close to the LaTeX
-- Suite snippet format, so the two can be kept in sync by hand.
--
--   LaTeX Suite                                   LuaSnip port
--   {trigger: "sr", replacement: "^{2}",          snip("sr", "mA", "^{2}")
--    options: "mA"}
--   {trigger: "rd", replacement: "^{$0}$1", ...}  snip("rd", "mA", fmta("^{<>}<>", { i(1), i(0) }))
--   [[0]]                                         cap(0)
--   ${VISUAL}                                     visual() + option "v"
--   ${GREEK} (in regex triggers)                  ${GREEK} (expanded from M.vars)
--
-- Options: t=text, m=math, M=block math, n=inline math, A=auto, r=regex,
--          w=word boundary, v=visual (requires a stored selection).

local cond = require("latexsuite.conditions")
local ls = require("luasnip")

local M = {}

-- Snippet variables (LaTeX Suite defaults, wrapped in non-capturing groups)
M.vars = {
    GREEK = "(?:alpha|beta|gamma|Gamma|delta|Delta|epsilon|varepsilon|zeta|eta|theta|vartheta|Theta|iota|kappa|lambda|Lambda|mu|nu|xi|omicron|pi|rho|varrho|sigma|Sigma|tau|upsilon|Upsilon|phi|varphi|Phi|chi|psi|omega|Omega)",
    SYMBOL = "(?:parallel|perp|partial|nabla|hbar|ell|infty|oplus|ominus|otimes|oslash|square|star|dagger|vee|wedge|subseteq|subset|supseteq|supset|emptyset|exists|nexists|forall|implies|impliedby|iff|setminus|neg|lor|land|bigcup|bigcap|cdot|times|simeq|approx)",
    MORE_SYMBOLS = "(?:leq|geq|neq|gg|ll|equiv|sim|propto|rightarrow|leftarrow|Rightarrow|Leftarrow|leftrightarrow|to|mapsto|cap|cup|in|sum|prod|exp|ln|log|det|dots|vdots|ddots|pm|mp|int|iint|iiint|oint)",
    ACCENT = "(?:dot|ddot|hat|bar|tilde|vec|underline|overline|mathbf|mathcal|mathrm|mathbb)",
}

local function expand_vars(trig)
    return (trig:gsub("%${([%u_]+)}", function(name)
        return assert(M.vars[name], "latexsuite: unknown snippet variable ${" .. name .. "}")
    end))
end

-- Auto-paired closers that should be removed when a trigger ends in an opener,
-- e.g. `lr(` + autopairs `)` -> `\left( | \right)` instead of `\left( | \right))`
local pairs_closer = { ["("] = ")", ["["] = "]", ["{"] = "}", ['"'] = '"' }

local function eat_autopair(_, line_to_cursor, matched_trigger)
    local closer = pairs_closer[matched_trigger:sub(-1)]
    if not closer then
        return {}
    end
    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col = cursor[1] - 1, cursor[2]
    local line = vim.api.nvim_get_current_line()
    if line:sub(col + 1, col + 1) ~= closer then
        return {}
    end
    return { clear_region = { from = { row, col - #matched_trigger }, to = { row, col + 1 } } }
end

--- Build a LuaSnip snippet context from a LaTeX Suite trigger + options string
---@param trig string
---@param opts string LaTeX Suite options, e.g. "rmA"
---@param extra? { priority?: integer, desc?: string, after_snippet?: boolean, midword?: boolean }
function M.ctx(trig, opts, extra)
    extra = extra or {}
    local o = {}
    for ch in opts:gmatch(".") do
        o[ch] = true
    end

    local context = { trig = trig, wordTrig = false, desc = extra.desc }
    if o.r then
        context.trig = "(?:" .. expand_vars(trig) .. ")"
        context.trigEngine = "ecma"
    end
    context.snippetType = o.A and "autosnippet" or "snippet"

    -- Mode condition (union of the selected modes; none selected means any mode)
    local mode
    for letter, c in pairs({ t = cond.text, m = cond.math, M = cond.block_math, n = cond.inline_math }) do
        if o[letter] then
            mode = mode and (mode + c) or c
        end
    end
    local condition = mode
    if o.w then
        condition = condition and (condition * cond.word_boundary) or cond.word_boundary
    end
    if o.v then
        condition = condition and (condition * cond.has_selection) or cond.has_selection
    end
    context.condition = condition and (condition * cond.not_in_command) or cond.not_in_command
    -- Word-like triggers do not expand in the middle of a word, unless they are
    -- meant to follow a letter (`midword`), e.g. `xsr` -> `x^{2}`
    if not o.r and trig:match("^%a+$") and not extra.midword then
        context.condition = context.condition * cond.not_mid_word
    end
    if extra.after_snippet then
        context.condition = context.condition * cond.after_snippet
    end
    context.show_condition = mode

    -- Autosnippets and regex snippets are not useful as completion items
    context.hidden = o.A or o.r or o.v or false

    -- LaTeX Suite resolves conflicts by priority, then by trigger length
    context.priority = 10000 * ((extra.priority or 0) + 2) + #context.trig

    context.resolveExpandParams = eat_autopair
    return context
end

--- Snippet in LaTeX Suite style: `snip(trigger, options, replacement, extra)`
---@param trig string
---@param opts string
---@param nodes string|table A plain replacement string or LuaSnip node(s)
---@param extra? { priority?: integer, desc?: string, after_snippet?: boolean, midword?: boolean }
function M.snip(trig, opts, nodes, extra)
    if type(nodes) == "string" then
        nodes = ls.text_node(vim.split(nodes, "\n", { plain = true }))
    end
    return ls.snippet(M.ctx(trig, opts, extra), nodes)
end

--- `[[n]]`: n-th (0-indexed) regex capture group
function M.cap(n)
    return ls.function_node(function(_, snip)
        return snip.captures[n + 1] or ""
    end)
end

--- `${VISUAL}`: the stored selection (see `store_selection_keys`)
function M.visual()
    return ls.function_node(function(_, snip)
        local raw = snip.env.LS_SELECT_RAW
        return (raw and #raw > 0) and raw or ""
    end)
end

--- `fmta` that keeps leading/trailing newlines and indentation verbatim
function M.fmta(str, nodes)
    return require("luasnip.extras.fmt").fmta(str, nodes, { trim_empty = false, dedent = false })
end

-- +- Auto-fraction ------------------------------------------+
-- Mirrors LaTeX Suite's `autofraction` settings.
M.autofraction_breaking_chars = "+-=\t $"
M.autofraction_excluded_envs = { { "^{", "}" }, { "\\pu{", "}" } }

local openers = { ["("] = true, ["["] = true, ["{"] = true }
local closers = { [")"] = true, ["]"] = true, ["}"] = true }

--- Whether `text` (the math before the cursor) is inside an excluded environment, e.g. `^{`
local function in_excluded_env(text)
    local depth = 0
    for idx = #text, 1, -1 do
        local ch = text:sub(idx, idx)
        if ch == "}" then
            depth = depth + 1
        elseif ch == "{" then
            if depth == 0 then
                for _, env in ipairs(M.autofraction_excluded_envs) do
                    if text:sub(1, idx):sub(-#env[1]) == env[1] then
                        return true
                    end
                end
            else
                depth = depth - 1
            end
        end
    end
    return false
end

--- Trigger engine: matches `<numerator>/`, where the numerator is the term before the cursor
local function fraction_engine()
    return function(line_to_cursor)
        if line_to_cursor:sub(-1) ~= "/" then
            return nil
        end
        local before = line_to_cursor:sub(1, -2)
        if before == "" or before:sub(-1) == "/" or in_excluded_env(before) then
            return nil
        end

        local depth, start = 0, #before
        while start >= 1 do
            local ch = before:sub(start, start)
            if closers[ch] then
                depth = depth + 1
            elseif openers[ch] then
                if depth == 0 then
                    break
                end
                depth = depth - 1
            elseif depth == 0 and M.autofraction_breaking_chars:find(ch, 1, true) then
                break
            end
            start = start - 1
        end
        if depth ~= 0 then
            return nil
        end

        local numerator = before:sub(start + 1)
        if numerator == "" then
            return nil
        end
        -- (a+b)/ -> \frac{a+b}{}
        if numerator:sub(1, 1) == "(" and numerator:sub(-1) == ")" then
            local d = 0
            local encloses = true
            for idx = 1, #numerator - 1 do
                local ch = numerator:sub(idx, idx)
                d = d + (ch == "(" and 1 or ch == ")" and -1 or 0)
                if d == 0 then
                    encloses = false
                    break
                end
            end
            if encloses then
                numerator = numerator:sub(2, -2)
            end
        end
        return before:sub(start + 1) .. "/", { numerator }
    end
end

function M.autofraction()
    local context = M.ctx("/", "mA", { desc = "Auto-fraction" })
    context.trigEngine = fraction_engine
    context.priority = 10000 * 1
    return ls.snippet(context, M.fmta([[\frac{<>}{<>}<>]], { M.cap(0), ls.insert_node(1), ls.insert_node(0) }))
end

return M
