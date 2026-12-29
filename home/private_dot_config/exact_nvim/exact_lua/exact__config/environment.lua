--+- Env: Kitty ---------------------------------------------+
if vim.env.TERM == "xterm-kitty" or vim.env.TERM == "kitty" then
    return
end

--+- Env: Neovide -------------------------------------------+
if vim.fn.exists("g:neovide") == 1 then
    vim.o.guifont = "Iosevka Nerd Font,Symbols Nerd Font:h11" -- -> Original love
    -- Iosevka fallback: VictorMono lacks glyphs VimTeX conceals to (e.g. ᵢ ⱼ ℕ); Windows' fallback renders them small and offset
    -- vim.o.guifont = "VictorMono Nerd Font,Iosevka Nerd Font,Symbols Nerd Font:h10" -- -> italics are a bit too much (caligraphy)
    -- vim.o.guifont = "Mononoki Nerd Font,Symbols Nerd Font:h12"
    -- vim.o.guifont = "Fantasque Sans Mono,Symbols Nerd Font:h11" -> curvy typewriter
    -- vim.o.guifont = "Hack,Symbols Nerd Font:h11" -> Slightly cooler version of Fira Code?
    -- vim.o.guifont = "Fira Code,Symbols Nerd Font:h11"
    -- vim.o.guifont = "JetBrains Mono,Symbols Nerd Font:h11" -> BORING

    -- If launched from a Windows path (no args), cd to Linux home
    if vim.fn.has("wsl") == 1 and vim.fn.getcwd():match("^/mnt/") and vim.fn.argc() == 0 then
        vim.cmd.cd(vim.env.HOME)
    end

    vim.o.mouse = "a"
    vim.keymap.set("n", "<C-S-c>", '"+y', { noremap = true })

    -- Allow Ctrl+V to paste in Neovide (WSL) like Ctrl+Shift+V.
    vim.keymap.set("n", "<C-v>", '"+p', { noremap = true })
    vim.keymap.set("x", "<C-v>", '"+p', { noremap = true })
    vim.keymap.set("c", "<C-v>", "<C-r>+", { noremap = true })
    vim.keymap.set("i", "<C-v>", "<C-r>+")
    vim.keymap.set("t", "<C-v>", '<C-\\><C-n>"+pi', { noremap = true })

    vim.keymap.set("n", "<C-S-v>", '"+p', { noremap = true })
    vim.keymap.set("c", "<C-S-v>", "<C-r>+", { noremap = true })
    vim.keymap.set("i", "<C-S-v>", "<C-r>+")
    vim.keymap.set("t", "<C-S-v>", '<C-\\><C-n>"+pi', { noremap = true })
end

--+- Env: WSL -----------------------------------------------+
if vim.fn.has("wsl") == 1 and vim.fn.exists("g:neovide") == 0 then
    -- vim.g.clipboard = "osc52"
    -- vim.g.clipboard = {
    --     name = "WslClipboard",
    --     copy = {
    --         ["+"] = "/mnt/c/Windows/System32/clip.exe",
    --         ["*"] = "/mnt/c/Windows/System32/clip.exe",
    --     },
    --     paste = {
    --         ["+"] = '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    --         ["*"] = '/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    --     },
    --     cache_enabled = 0,
    -- }

    -- Confirmed to work in WSL + Alacritty + Neovim
    local function paste()
        return {
            vim.split(vim.fn.getreg(""), "\n"),
            vim.fn.getregtype(""),
        }
    end

    vim.g.clipboard = {
        name = "OSC 52",
        copy = {
            ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
            ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
        },
        paste = {

            ["+"] = paste,
            ["*"] = paste,
        },
    }

    vim.cmd([[
        if exists('g:loaded_clipboard_provider')
          unlet g:loaded_clipboard_provider
          runtime autoload/provider/clipboard.vim
        endif
    ]])
end
