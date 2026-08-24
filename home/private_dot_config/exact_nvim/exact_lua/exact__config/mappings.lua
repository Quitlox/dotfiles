-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Fix - for some reason the default "<C-I>" binding doesn't work without this (given that I map "<Tab>")
vim.keymap.set("n", "<C-I>", "<C-I>", { noremap = true })

-- Save
vim.keymap.set({ "n" }, "<C-s>", "<cmd>w<CR>", { desc = "Save" })
vim.keymap.set({ "n" }, "<C-S-s>", "<cmd>wa<CR>", { desc = "Save All" })

-- Delete Word
vim.keymap.set("i", "<C-BS>", "<C-w>", { noremap = true })
vim.keymap.set("i", "<C-h>", "<C-w>", { noremap = true })
vim.keymap.set("c", "<C-BS>", "<C-w>", { noremap = true })
vim.keymap.set("c", "<C-h>", "<C-w>", { noremap = true })

-- Disable defaults
vim.keymap.set("n", "<C-w>d", "<nop>")
vim.keymap.set("n", "<C-w><C-d>", "<nop>")

-- LSP Defaults
-- vim.keymap.set("n", "grr", vim.lsp.buf.references, { desc = "References" }) -- Overwritten by glance
-- vim.keymap.set("n", "gri", vim.lsp.buf.implementation, { desc = "Implementation" }) -- Overwritten by glance
vim.keymap.set("n", "grn", vim.lsp.buf.rename, { desc = "Rename" })

-- Automatically add semicolon or comma at the end of the line in INSERT mode
vim.keymap.set("i", ";;", "<ESC>A;")
vim.keymap.set("i", ",,", "<ESC>A,")

-- Misc
vim.keymap.set("n", "ycc", "yygccp", { remap = true }) -- copy and comment
vim.keymap.set("x", "/", "<Esc>/\\%V") -- search within visual selection

-- +---------------------------------------------------------+
-- | Vim Editing                                             |
-- +---------------------------------------------------------+

-- Make paste reselect yank
vim.keymap.set("x", "p", "pgvy", { noremap = true })

-- Ensure cursor stays in place when janking selection
vim.keymap.set("v", "y", "ygv<Esc>", { noremap = true })

-- Keep cursor centered when jumping
vim.keymap.set("n", "n", "nzzzv", { noremap = true })
vim.keymap.set("n", "N", "Nzzzv", { noremap = true })
vim.keymap.set("n", "J", "mzJ`z", { noremap = true })

-- Navigating with soft wrapping and other common navigations
vim.keymap.set({ "n", "x" }, "j", "gj", { noremap = true })
vim.keymap.set({ "n", "x" }, "gj", "j", { noremap = true })
vim.keymap.set({ "n", "x" }, "k", "gk", { noremap = true })
vim.keymap.set({ "n", "x" }, "gk", "k", { noremap = true })

-- Undo breakpoints
vim.keymap.set("i", ",", ",<c-g>u", { noremap = true })
vim.keymap.set("i", ".", ".<c-g>u", { noremap = true })
vim.keymap.set("i", "!", "!<c-g>u", { noremap = true })
vim.keymap.set("i", "?", "?<c-g>u", { noremap = true })

-- Re-select blocks after indenting in visual/select mode
vim.keymap.set("x", "<", "<gv", { noremap = true })
vim.keymap.set("x", ">", ">gv", { noremap = true })
vim.keymap.set("v", "=", "=gv", { noremap = true })

-- Disable highlight when <leader><cr> is pressed
vim.keymap.set("n", "<leader><cr>", ":noh<cr>", { silent = true })

-- Enter command mode from visual mode (removed - was preventing automatic '<,'> range)
-- vim.keymap.set("v", ":", ":<C-U>", { noremap = true })

-- Navigate to closed folds
local function goto_closed_fold(direction)
    local line = vim.fn.line(".")
    local last = vim.fn.line("$")
    local step = direction > 0 and 1 or -1
    line = line + step
    while line >= 1 and line <= last do
        local fold_line = direction > 0 and vim.fn.foldclosed(line) or vim.fn.foldclosedend(line)
        if fold_line ~= -1 then
            vim.api.nvim_win_set_cursor(0, { fold_line, 0 })
            return
        end
        line = line + step
    end
    vim.notify("No more closed folds in this direction", vim.log.levels.INFO)
end

-- stylua: ignore start
vim.keymap.set("n", "]z", function()goto_closed_fold(1)end, { desc = "Next closed fold" })
vim.keymap.set("n", "[z", function()goto_closed_fold(-1)end, { desc = "Previous closed fold" })
-- stylua: ignore end

-- +---------------------------------------------------------+
-- | Window                                                  |
-- +---------------------------------------------------------+

-- Window navigations
vim.keymap.set({ "n", "v" }, "<C-h>", "<C-w>h")
vim.keymap.set({ "n", "v" }, "<C-j>", "<C-w>j")
vim.keymap.set({ "n", "v" }, "<C-k>", "<C-w>k")
vim.keymap.set({ "n", "v" }, "<C-l>", "<C-w>l")
-- Terminal window navigation, only for plain ':term' buffers.
-- Plugin terminals (snacks, sidekick, ...) set their own filetype and are skipped.
vim.api.nvim_create_autocmd("TermOpen", {
    group = vim.api.nvim_create_augroup("MyTermNavigation", { clear = true }),
    callback = function(args)
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(args.buf) or vim.bo[args.buf].filetype ~= "" then
                return
            end
            vim.keymap.set("t", "<C-h>", "<cmd>wincmd h<cr>", { buffer = args.buf })
            vim.keymap.set("t", "<C-j>", "<cmd>wincmd j<cr>", { buffer = args.buf })
            vim.keymap.set("t", "<C-k>", "<cmd>wincmd k<cr>", { buffer = args.buf })
            vim.keymap.set("t", "<C-l>", "<cmd>wincmd l<cr>", { buffer = args.buf })
        end)
    end,
})

-- Close the window if it is not the current window and
-- the filetype is not equals to 'NvimTree'
local function window_only()
    local tabpage = vim.api.nvim_get_current_tabpage()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tabpage)) do
        if win ~= vim.api.nvim_get_current_win() and vim.api.nvim_win_is_valid(win) then
            -- Check if the window is a floating window
            local config = vim.api.nvim_win_get_config(win)
            if config.relative == "" then -- Not a floating window
                vim.api.nvim_win_close(win, false)
            end
        end
    end
end

-- Safe window close function
local function safe_window_close()
    if #vim.api.nvim_list_wins() > 1 then
        vim.cmd("close")
    else
        vim.notify("Cannot close last window", vim.log.levels.WARN)
    end
end

vim.keymap.set("n", "<leader>wo", window_only, { desc = "Window Only" })
vim.keymap.set("n", "<leader>wv", "<C-W>s", { desc = "Window vSplit" })
vim.keymap.set("n", "<leader>wb", "<C-W>v", { desc = "Window Split" })
vim.keymap.set("n", "<leader>wd", safe_window_close, { desc = "Window Delete" })

-- Resize window using <ctrl> arrow keys (edgy-aware)
local function resize(dim, amount)
    return function()
        local ok, edgy = pcall(require, "edgy")
        local win = ok and edgy.get_win()
        if win then
            win:resize(dim, amount)
        elseif dim == "width" then
            vim.cmd("vertical resize " .. (amount > 0 and "+" or "") .. amount)
        else
            vim.cmd("resize " .. (amount > 0 and "+" or "") .. amount)
        end
    end
end

vim.keymap.set("n", "<C-Up>", resize("height", 2), { desc = "which_key_ignore" })
vim.keymap.set("n", "<C-Down>", resize("height", -2), { desc = "which_key_ignore" })
vim.keymap.set("n", "<C-Left>", resize("width", -2), { desc = "which_key_ignore" })
vim.keymap.set("n", "<C-Right>", resize("width", 2), { desc = "which_key_ignore" })

-- +---------------------------------------------------------+
-- | Buffers                                                 |
-- +---------------------------------------------------------+

--+- Function: Close Other Buffers --------------------------+
-- stylua: ignore start
vim.keymap.set("n", "<leader>bd", function() require('snacks').bufdelete.delete() end, { desc = "Buffer Delete" })
vim.keymap.set("n", "<leader>bo", function() require('snacks').bufdelete.other() end, { desc = "Buffer Only" })
-- stylua: ignore end

-- +---------------------------------------------------------+
-- | Tab                                                     |
-- +---------------------------------------------------------+

vim.keymap.set("n", "<tab>l", "<cmd>tablast<cr>", { desc = "Tab Last" })
vim.keymap.set("n", "<tab>f", "<cmd>tabfirst<cr>", { desc = "Tab First" })
vim.keymap.set("n", "<tab>o", "<cmd>tabonly<cr>", { desc = "Tab Only" })
vim.keymap.set("n", "<tab><tab>", "<cmd>tabnew<cr>", { desc = "Tab New" })
vim.keymap.set("n", "<tab>d", "<cmd>tabclose<cr>", { desc = "Tab Close" })

vim.keymap.set("n", "[<tab>", "<cmd>tabprevious<cr>", { desc = "Prev Tabpage" })
vim.keymap.set("n", "]<tab>", "<cmd>tabnext<cr>", { desc = "Next Tabpage" })

-- +---------------------------------------------------------+
-- | Command Mode                                            |
-- +---------------------------------------------------------+

-- Command mode mappings:
vim.keymap.set("x", "<C-A>", "<Home>")
vim.keymap.set("x", "<C-E>", "<End>")
vim.keymap.set("x", "<C-K>", "<C-U>")
vim.keymap.set("x", "<C-P>", "<Up>")
vim.keymap.set("x", "<C-N>", "<Down>")

-- +---------------------------------------------------------+
-- | Miscellaneous                                           |
-- +---------------------------------------------------------+

-- De-dent by one shiftwidth in insert mode
vim.keymap.set("i", "<S-Tab>", "<C-D>", { desc = "De-indent line" })

-- Do not add { and } to jumplist
vim.keymap.set("n", "}", function() vim.cmd("keepjumps norm! " .. vim.v.count1 .. "}") end, { silent = true })
vim.keymap.set("n", "{", function() vim.cmd("keepjumps norm! " .. vim.v.count1 .. "{") end, { silent = true })

-- Workaround for exiting neovim
-- https://github.com/neovim/neovim/issues/14061
vim.cmd([[
    command Z wa | qa
    cabbrev xa Z
]])

-- Copy error message
vim.keymap.set("n", "<leader>vM", "<cmd>let @*=trim(execute('1messages'))<CR><cmd>echo 'copied'<CR>", { desc = "Copy Messages" })
