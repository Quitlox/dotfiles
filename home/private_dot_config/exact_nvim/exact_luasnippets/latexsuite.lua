-- +---------------------------------------------------------+
-- | LaTeX Suite snippets (ported from Obsidian LaTeX Suite) |
-- +---------------------------------------------------------+
-- Source: Obsidian vault `LaTeX Suite Snippets/{default,custom}-snippets.js`.
-- Kept in the same order as the original files, to ease syncing by hand.
-- See `lua/latexsuite/init.lua` for the mapping between both formats.
--
-- Differences with Obsidian:
--  - Tabstops are numbered from 1 (LaTeX Suite starts at $0); a trailing empty
--    tabstop becomes i(0).
--  - Visual snippets have the "v" option: select text, press <Tab>, then type the trigger.
--  - The non-visual `(`, `[` and `{` pair snippets are left to nvim-autopairs.

local ls = require("luasnip")
local i, f, rep = ls.insert_node, ls.function_node, require("luasnip.extras").rep
local L = require("latexsuite")
local snip, fmta, cap, visual = L.snip, L.fmta, L.cap, L.visual

-- stylua: ignore start
return {
    -- +----------------------------------------------------------+
    -- | default-snippets.js                                      |
    -- +----------------------------------------------------------+

    -- Math mode
    snip("mk", "tA", fmta("$<>$", { i(1) })),
    snip("dm", "tAw", fmta("$$\n\t<>\n$$", { i(1) })),
    snip([[(?<=\S.*)dm]], "rtAw", fmta("\n$$\n\t<>\n$$", { i(1) }), { priority = 1 }),

    snip([[([^\\])beg]], "rMA", fmta("<>\\begin{<>}\n\t<>\n\\end{<>}", { cap(0), i(1), i(2), rep(1) })),
    snip([[([^\\])beg]], "rnA", fmta("<>\\begin{<>}<>\\end{<>}", { cap(0), i(1), i(2), rep(1) })),

    -- Greek letters
    snip("@a", "mA", [[\alpha]]),
    snip("@b", "mA", [[\beta]]),
    snip("@g", "mA", [[\gamma]]),
    snip("@G", "mA", [[\Gamma]]),
    snip("@d", "mA", [[\delta]]),
    snip("@D", "mA", [[\Delta]]),
    snip("@e", "mA", [[\epsilon]]),
    snip(":e", "mA", [[\varepsilon]]),
    snip("@z", "mA", [[\zeta]]),
    snip("@t", "mA", [[\theta]]),
    snip("@T", "mA", [[\Theta]]),
    snip(":t", "mA", [[\vartheta]]),
    snip("@i", "mA", [[\iota]]),
    snip("@k", "mA", [[\kappa]]),
    snip("@l", "mA", [[\lambda]]),
    snip("@L", "mA", [[\Lambda]]),
    snip("@s", "mA", [[\sigma]]),
    snip("@S", "mA", [[\Sigma]]),
    snip("@u", "mA", [[\upsilon]]),
    snip("@U", "mA", [[\Upsilon]]),
    snip("@o", "mA", [[\omega]]),
    snip("@O", "mA", [[\Omega]]),
    snip("ome", "mA", [[\omega]]),
    snip("Ome", "mA", [[\Omega]]),

    -- Text environment
    snip("text", "mA", fmta([[\text{<>}<>]], { i(1), i(0) })),
    snip('"', "mA", fmta([[\text{<>}<>]], { i(1), i(0) })),

    -- Basic operations
    snip("sr", "mA", "^{2}", { midword = true }),
    snip("cb", "mA", "^{3}", { midword = true }),
    snip("rd", "mA", fmta("^{<>}<>", { i(1), i(0) }), { midword = true }),
    snip("_", "mA", fmta("_{<>}<>", { i(1), i(0) })),
    snip("sts", "mA", fmta([[_\text{<>}]], { i(1) }), { midword = true }),
    snip("sq", "mA", fmta([[\sqrt{<>}<>]], { i(1), i(0) })),
    snip("//", "mA", fmta([[\frac{<>}{<>}<>]], { i(1), i(2), i(0) })),
    snip("ee", "mA", fmta("e^{<>}<>", { i(1), i(0) })),
    snip("invs", "mA", "^{-1}", { midword = true }),

    snip([[([^\\])(exp|log|ln)]], "rmA", fmta([[<>\<>]], { cap(0), cap(1) })),
    snip("conj", "mA", "^{*}", { midword = true }),
    snip("Re", "mA", [[\mathrm{Re}]]),
    snip("Im", "mA", [[\mathrm{Im}]]),
    snip("bf", "mA", fmta([[\mathbf{<>}]], { i(1) })),
    snip("rm", "mA", fmta([[\mathrm{<>}<>]], { i(1), i(0) })),

    -- Linear algebra
    snip([[([^\\])(det)]], "rmA", fmta([[<>\<>]], { cap(0), cap(1) })),
    snip("trace", "mA", [[\mathrm{Tr}]]),

    -- More operations
    snip("([a-zA-Z])hat", "rmA", fmta([[\hat{<>}]], { cap(0) })),
    snip("([a-zA-Z])bar", "rmA", fmta([[\bar{<>}]], { cap(0) })),
    snip("([a-zA-Z])dot", "rmA", fmta([[\dot{<>}]], { cap(0) }), { priority = -1 }),
    snip("([a-zA-Z])ddot", "rmA", fmta([[\ddot{<>}]], { cap(0) }), { priority = 1 }),
    snip("([a-zA-Z])tilde", "rmA", fmta([[\tilde{<>}]], { cap(0) })),
    snip("([a-zA-Z])und", "rmA", fmta([[\underline{<>}]], { cap(0) })),
    snip("([a-zA-Z])vec", "rmA", fmta([[\vec{<>}]], { cap(0) })),
    snip([[([a-zA-Z]),\.]], "rmA", fmta([[\mathbf{<>}]], { cap(0) })),
    snip([[([a-zA-Z])\.,]], "rmA", fmta([[\mathbf{<>}]], { cap(0) })),
    snip([[\\(${GREEK}),\.]], "rmA", fmta([[\boldsymbol{\<>}]], { cap(0) })),
    snip([[\\(${GREEK})\.,]], "rmA", fmta([[\boldsymbol{\<>}]], { cap(0) })),

    snip("hat", "mA", fmta([[\hat{<>}<>]], { i(1), i(0) })),
    snip("bar", "mA", fmta([[\bar{<>}<>]], { i(1), i(0) })),
    snip("dot", "mA", fmta([[\dot{<>}<>]], { i(1), i(0) }), { priority = -1 }),
    snip("ddot", "mA", fmta([[\ddot{<>}<>]], { i(1), i(0) })),
    snip("cdot", "mA", [[\cdot]]),
    snip("tilde", "mA", fmta([[\tilde{<>}<>]], { i(1), i(0) })),
    snip("und", "mA", fmta([[\underline{<>}<>]], { i(1), i(0) })),
    snip("vec", "mA", fmta([[\vec{<>}<>]], { i(1), i(0) })),
    snip("pmod", "mA", fmta([[\pmod{<>}<>]], { i(1, "n"), i(0) }), { desc = [[Parenthesized modulo (\pmod{n})]] }),

    -- Auto letter subscript
    --
    -- x3 -> x_{3}, \alpha3 -> \alpha_{3}
    snip([[(\\${GREEK}|[A-Za-z])(\d)]], "rmA", fmta("<>_{<>}", { cap(0), cap(1) }), { priority = -1 }),
    -- x_{3}4 -> x_{34}, \alpha_{3}4 -> \alpha_{34}
    snip([[(\\${GREEK}|[A-Za-z])_\{(\d+)\}(\d)]], "rmA", fmta("<>_{<><>}", { cap(0), cap(1), cap(2) }), { priority = -1 }),
    -- \dot{x}3 -> \dot{x}_{3}, \dot{\alpha}3 -> \dot{\alpha}_{3}
    snip([[\\(${ACCENT})\{(\\${GREEK}|[A-Za-z])\}(\d)]], "rmA", fmta([[\<>{<>}_{<>}]], { cap(0), cap(1), cap(2) }), { priority = -1 }),
    -- \dot{x}_{3}4 -> \dot{x}_{34}
    snip([[\\(${ACCENT})\{(\\${GREEK}|[A-Za-z])\}_\{(\d+)\}(\d)]], "rmA", fmta([[\<>{<>}_{<><>}]], { cap(0), cap(1), cap(2), cap(3) }), { priority = -1 }),
    -- \dot{\vec{a}}3 -> \dot{\vec{a}}_{3}
    snip([[\\(${ACCENT})\{\\(${ACCENT})\{(\\${GREEK}|[A-Za-z])\}\}(\d)]], "rmA", fmta([[\<>{\<>{<>}}_{<>}]], { cap(0), cap(1), cap(2), cap(3) }), { priority = -1 }),
    -- \dot{\vec{a}}_{3}4 -> \dot{\vec{a}}_{34}
    snip([[\\(${ACCENT})\{\\(${ACCENT})\{(\\${GREEK}|[A-Za-z])\}\}_\{(\d+)\}(\d)]], "rmA", fmta([[\<>{\<>{<>}}_{<><>}]], { cap(0), cap(1), cap(2), cap(3), cap(4) }), { priority = -1 }),

    snip("xnn", "mA", "x_{n}"),
    snip([[\xii]], "mA", "x_{i}", { priority = 1 }),
    snip("xjj", "mA", "x_{j}"),
    snip("xp1", "mA", "x_{n+1}"),
    snip("ynn", "mA", "y_{n}"),
    snip("yii", "mA", "y_{i}"),
    snip("yjj", "mA", "y_{j}"),

    -- Symbols
    snip("ooo", "mA", [[\infty]]),
    snip("sum", "mA", [[\sum]]),
    snip("prod", "mA", [[\prod]]),
    snip([[\sum]], "m", fmta([[\sum_{<>=<>}^{<>}<>]], { i(1, "i"), i(2, "1"), i(3, "N"), i(0) })),
    snip([[\prod]], "m", fmta([[\prod_{<>=<>}^{<>}<>]], { i(1, "i"), i(2, "1"), i(3, "N"), i(0) })),
    snip("lim", "mA", fmta([[\lim_{<> \to <>}<>]], { i(1, "n"), i(2, [[\infty]]), i(0) })),
    snip("+-", "mA", [[\pm]]),
    snip("-+", "mA", [[\mp]]),
    snip("...", "mA", [[\dots]]),
    snip("nabl", "mA", [[\nabla]]),
    -- The operator nabla is also called del, but using "del" as a trigger conflicts with the greek letter delta.
    -- snip("del", "mA", [[\nabla]]),
    snip("xx", "mA", [[\times]], { midword = true }),
    snip("**", "mA", [[\cdot]]),
    snip("para", "mA", [[\parallel]]),

    snip("===", "mA", [[\equiv]]),
    snip("!=", "mA", [[\neq]]),
    snip(">=", "mA", [[\geq]]),
    snip("<=", "mA", [[\leq]]),
    snip(">>", "mA", [[\gg]]),
    snip("<<", "mA", [[\ll]]),
    snip("simm", "mA", [[\sim]]),
    snip("sim=", "mA", [[\simeq]]),
    snip("prop", "mA", [[\propto]]),

    snip("<->", "mA", [[\leftrightarrow]]),
    snip("->", "mA", [[\to]]),
    snip("!>", "mA", [[\mapsto]]),
    snip("=>", "mA", [[\implies]]),
    snip("=<", "mA", [[\impliedby]]),

    snip("and", "mA", [[\cap]]),
    snip("orr", "mA", [[\cup]]),
    snip("inn", "mA", [[\in]]),
    snip("notin", "mA", [[\not\in]]),
    snip([[\\\]], "mA", [[\setminus]]),
    snip("sub=", "mA", [[\subseteq]]),
    snip("sup=", "mA", [[\supseteq]]),
    snip("eset", "mA", [[\emptyset]]),
    snip("set", "mA", fmta([[\{<>\}<>]], { i(1), i(0) })),
    snip([[e\xi sts]], "mA", [[\exists]], { priority = 1 }),

    snip("LL", "mA", [[\mathcal{L}]]),
    snip("HH", "mA", [[\mathcal{H}]]),
    snip("CC", "mA", [[\mathbb{C}]]),
    snip("RR", "mA", [[\mathbb{R}]]),
    snip("ZZ", "mA", [[\mathbb{Z}]]),
    snip("NN", "mA", [[\mathbb{N}]]),

    -- Handle spaces and backslashes
    snip([[([^\\])(${GREEK})]], "rmA", fmta([[<>\<>]], { cap(0), cap(1) }), { desc = "Add backslash before Greek letters" }),
    snip([[([^\\])(${SYMBOL})]], "rmA", fmta([[<>\<>]], { cap(0), cap(1) }), { desc = "Add backslash before symbols" }),

    -- Insert space after Greek letters and symbols (only when the command was
    -- inserted by a snippet, so hand-typed commands like `\num` are left alone)
    snip([[\\(${GREEK}|${SYMBOL}|${MORE_SYMBOLS})([A-Za-z])]], "rmA", fmta([[\<> <>]], { cap(0), cap(1) }), { after_snippet = true }),
    snip([[\\(${GREEK}|${SYMBOL}) sr]], "rmA", fmta([[\<>^{2}]], { cap(0) })),
    snip([[\\(${GREEK}|${SYMBOL}) cb]], "rmA", fmta([[\<>^{3}]], { cap(0) })),
    snip([[\\(${GREEK}|${SYMBOL}) rd]], "rmA", fmta([[\<>^{<>}<>]], { cap(0), i(1), i(0) })),
    snip([[\\(${GREEK}) hat]], "rmA", fmta([[\hat{\<>}]], { cap(0) })),
    snip([[\\(${GREEK}) dot]], "rmA", fmta([[\dot{\<>}]], { cap(0) })),
    snip([[\\(${GREEK}) bar]], "rmA", fmta([[\bar{\<>}]], { cap(0) })),
    snip([[\\(${GREEK}) vec]], "rmA", fmta([[\vec{\<>}]], { cap(0) })),
    snip([[\\(${GREEK}) tilde]], "rmA", fmta([[\tilde{\<>}]], { cap(0) })),
    snip([[\\(${GREEK}) und]], "rmA", fmta([[\underline{\<>}]], { cap(0) })),

    -- Derivatives and integrals
    snip("par", "m", fmta([[\frac{\partial <>}{\partial <>}<>]], { i(1, "y"), i(2, "x"), i(0) })),
    snip("pa([A-Za-z])([A-Za-z])", "rm", fmta([[\frac{\partial <>}{\partial <>}]], { cap(0), cap(1) })),
    snip("ddt", "mA", [[\frac{d}{dt}]]),

    snip([[([^\\])int]], "rmA", fmta([[<>\int]], { cap(0) }), { priority = -1 }),
    snip([[\int]], "m", fmta([[\int <> \, d<><>]], { i(1), i(2, "x"), i(0) })),
    snip("dint", "mA", fmta([[\int_{<>}^{<>} <> \, d<><>]], { i(1, "0"), i(2, "1"), i(3), i(4, "x"), i(0) })),
    snip("oint", "mA", [[\oint]]),
    snip("iint", "mA", [[\iint]]),
    snip("iiint", "mA", [[\iiint]]),
    snip("oinf", "mA", fmta([[\int_{0}^{\infty} <> \, d<><>]], { i(1), i(2, "x"), i(0) })),
    snip("infi", "mA", fmta([[\int_{-\infty}^{\infty} <> \, d<><>]], { i(1), i(2, "x"), i(0) })),

    -- Trigonometry
    snip([[([^\\])(arcsin|sin|arccos|cos|arctan|tan|csc|sec|cot)]], "rmA", fmta([[<>\<>]], { cap(0), cap(1) }), { desc = "Add backslash before trig funcs" }),
    snip([[\\(arcsin|sin|arccos|cos|arctan|tan|csc|sec|cot)([A-Za-gi-z])]], "rmA", fmta([[\<> <>]], { cap(0), cap(1) }), { after_snippet = true, desc = "Add space after trig funcs. Skips letter h to allow sinh, cosh, etc." }),
    snip([[\\(sinh|cosh|tanh|coth)([A-Za-z])]], "rmA", fmta([[\<> <>]], { cap(0), cap(1) }), { after_snippet = true, desc = "Add space after hyperbolic trig funcs" }),
    snip("(arccsc|arcsec|arccot)", "rmA", fmta([[\operatorname{<>}<>]], { cap(0), i(0) }), { priority = 1, desc = "Inverse trig functions, Are not built-in MathJax functions" }),

    -- Visual operations
    snip("U", "mAv", fmta([[\underbrace{<>}_{<>}]], { visual(), i(1) })),
    snip("O", "mAv", fmta([[\overbrace{<>}^{<>}]], { visual(), i(1) })),
    snip("B", "mAv", fmta([[\underset{<>}{<>}]], { i(1), visual() })),
    snip("C", "mAv", fmta([[\cancel{<>}]], { visual() })),
    snip("K", "mAv", fmta([[\cancelto{<>}{<>}]], { i(1), visual() })),
    snip("S", "mAv", fmta([[\sqrt{<>}]], { visual() })),

    -- Physics
    snip("kbt", "mA", "k_{B}T"),
    snip("msun", "mA", [[M_{\odot}]]),

    -- Quantum mechanics
    snip("dag", "mA", [[^{\dagger}]], { midword = true }),
    snip("o+", "mA", [[\oplus]]),
    snip("ox", "mA", [[\otimes]]),
    snip("bra", "mA", fmta([[\bra{<>}<>]], { i(1), i(0) })),
    snip("ket", "mA", fmta([[\ket{<>}<>]], { i(1), i(0) })),
    snip("brk", "mA", fmta([[\braket{<>|<>}<>]], { i(1), i(2), i(0) })),
    snip("outer", "mA", fmta([[\ket{<>}\bra{<>}<>]], { i(1, [[\psi]]), rep(1), i(0) })),

    -- Chemistry
    snip("pu", "mA", fmta([[\pu{<>}]], { i(1) })),
    snip("cee", "mA", fmta([[\ce{<>}]], { i(1) })),
    snip("he4", "mA", "{}^{4}_{2}He"),
    snip("he3", "mA", "{}^{3}_{2}He"),
    snip("iso", "mA", fmta("{}^{<>}_{<>}<>", { i(1, "4"), i(2, "2"), i(3, "He") })),

    -- Environments
    -- Here the regex syntax [pbBvV]mat is used to match pmat, bmat, Bmat, vmat, Vmat
    snip("([pbBvV]mat)", "rMA", fmta("\\begin{<>rix}\n<>\n\\end{<>rix}", { cap(0), i(1), cap(0) }), { desc = "Matrix environments with new lines" }),
    snip("(matrix|cases|align|array)", "rMA", fmta("\\begin{<>}\n<>\n\\end{<>}", { cap(0), i(1), cap(0) }), { desc = "Miscellaneous environments with new lines" }),
    snip("([pbBvV]mat)", "rnA", fmta([[\begin{<>rix}<>\end{<>rix}]], { cap(0), i(1), cap(0) })),
    snip("(matrix|cases|align|array)", "rnA", fmta([[\begin{<>}<>\end{<>}]], { cap(0), i(1), cap(0) })),

    -- Brackets
    snip("avg", "mA", fmta([[\langle <>\rangle<>]], { i(1), i(0) })),
    snip("norm", "mA", fmta([[\lvert <>\rvert<>]], { i(1), i(0) }), { priority = 1 }),
    snip("Norm", "mA", fmta([[\lVert <>\rVert<>]], { i(1), i(0) }), { priority = 1 }),
    snip("ceil", "mA", fmta([[\lceil <>\rceil<>]], { i(1), i(0) })),
    snip("floor", "mA", fmta([[\lfloor <>\rfloor<>]], { i(1), i(0) })),
    -- For the modulo operator, see the section "More operations" above
    snip("mod", "mA", fmta("|<>|<>", { i(1), i(0) })),
    snip("(", "mAv", fmta("(<>)", { visual() })),
    snip("[", "mAv", fmta("[<>]", { visual() })),
    snip("{", "mAv", fmta("{<>}", { visual() })),
    -- NOTE: non-visual `(`, `{` and `[` pairs are handled by nvim-autopairs
    snip("lr(", "mA", fmta([[\left(<>\right)<>]], { i(1), i(0) })),
    snip("lr{", "mA", fmta([[\left\{<>\right\}<>]], { i(1), i(0) })),
    snip("lr[", "mA", fmta([[\left[<>\right]<>]], { i(1), i(0) })),
    snip("lr|", "mA", fmta([[\left|<>\right|<>]], { i(1), i(0) })),
    snip("lra", "mA", fmta([[\left<<<>\right>><>]], { i(1), i(0) })),

    -- Snippet replacements can have placeholders.
    snip("tayl", "mA", fmta([[<>(<> + <>) = <>(<>) + <>'(<>)<> + <>''(<>) \frac{<>^{2}}{2!} + \dots<>]], {
        i(1, "f"), i(2, "x"), i(3, "h"), rep(1), rep(2), rep(1), rep(2), rep(3), rep(1), rep(2), rep(3), i(0),
    }), { desc = "Taylor expansion" }),

    -- Snippet replacements can also be (Lua) functions.
    snip([[iden(\d)]], "rmA", f(function(_, s)
        local n = tonumber(s.captures[1])
        local lines = { [[\begin{pmatrix}]] }
        for row = 1, n do
            local cells = {}
            for col = 1, n do
                cells[col] = row == col and "1" or "0"
            end
            table.insert(lines, table.concat(cells, " & ") .. (row < n and [[ \\]] or ""))
        end
        table.insert(lines, [[\end{pmatrix}]])
        return lines
    end), { desc = "N x N identity matrix" }),
    snip([[^([ \t]*>*)(\d+[.)]|[-*+])([ \t]+)(.*)dm]], "rtA", fmta("<><><><>\n<>$$\n<>\t<>\n<>$$", (function()
        local indent = function()
            return f(function(_, s)
                return s.captures[1] .. string.rep(" ", #s.captures[2]) .. s.captures[3]
            end)
        end
        return { cap(0), cap(1), cap(2), cap(3), indent(), indent(), i(1), indent() }
    end)()), { priority = 2, desc = "Display math when in a list" }),

    -- +----------------------------------------------------------+
    -- | custom-snippets.js                                       |
    -- +----------------------------------------------------------+

    snip("ssub=", "mA", [[\sqsubseteq]]),
    snip("before", "mA", [[\sqsubseteq]], { desc = "Abstract interpretation: 'is more precise than / before' in the abstract domain lattice" }),

    -- Lattice theory: join (lub) and meet (glb)
    snip("lub", "mA", [[\sqcup]], { desc = "Join / least upper bound" }),
    snip("glb", "mA", [[\sqcap]], { desc = "Meet / greatest lower bound" }),
    snip("Lub", "mA", fmta([[\bigsqcup_{<>}<>]], { i(1, [[i \in I]]), i(0) }), { desc = "Indexed/infinite join (lub)" }),
    snip("Glb", "mA", fmta([[\bigsqcap_{<>}<>]], { i(1, [[i \in I]]), i(0) }), { desc = "Indexed/infinite meet (glb)" }),

    -- Blackboard-bold sets (extends the default LL/HH/CC/RR/ZZ/NN group)
    snip("PP", "mA", [[\mathbb{P}]]),
    snip("FF", "mA", [[\mathbb{F}]]),
    snip("XX", "mA", [[\mathbb{X}]]),

    -- \mathcal shortcuts (lower+upper letter, mirrors the LL/HH group style)
    snip("rR", "mA", [[\mathcal{R}]]),
    snip("vV", "mA", [[\mathcal{V}]]),
    snip("pP", "mA", [[\mathcal{P}]]),

    -- \mathcal: "Acal" -> \mathcal{A} (uppercase letter + cal)
    snip("([A-Z])cal", "rmA", fmta([[\mathcal{<>}]], { cap(0) }), { desc = [[Calligraphic letter, e.g. Acal -> \mathcal{A}]] }),
    -- General fallback with a placeholder: "mcal" -> \mathcal{ }
    snip("mcal", "mA", fmta([[\mathcal{<>}<>]], { i(1), i(0) }), { desc = "Calligraphic with cursor placeholder" }),

    -- Auto-subscript a single letter/digit typed right after \mathbb{X}
    -- e.g. \mathbb{F}q -> \mathbb{F}_{q},  \mathbb{F}2 -> \mathbb{F}_{2}
    -- (inside kept to [A-Z] so \mathbb{1} indicator functions are unaffected)
    snip([[\\mathbb\{([A-Z])\}([a-zA-Z0-9])]], "rmA", fmta([[\mathbb{<>}_{<>}]], { cap(0), cap(1) }), { priority = 1, desc = [[Auto-subscript single char after \mathbb{}]] }),

    -- Generalise the x/y ii,jj shortcuts to any single-letter variable
    -- e.g. aii -> a_{i},  zjj -> z_{j}
    snip("([a-zA-Z])ii", "rmA", fmta("<>_{i}", { cap(0) }), { desc = "letter + ii -> letter_{i}" }),
    snip("([a-zA-Z])jj", "rmA", fmta("<>_{j}", { cap(0) }), { desc = "letter + jj -> letter_{j}" }),

    -- +----------------------------------------------------------+
    -- | Neovim only                                              |
    -- +----------------------------------------------------------+

    -- Auto-fraction (LaTeX Suite's `autofraction` setting): x/ -> \frac{x}{}
    L.autofraction(),
}
-- stylua: ignore end
