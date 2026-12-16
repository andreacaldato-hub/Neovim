# Neovim

My Lua **Neovim** config built around **lazy.nvim**, native LSP + **Mason**,
**blink.cmp** for completion, **conform.nvim** for formatting, and **Neogit**
for Git.

Code syntax highlighting uses **OneDark Pro**, while UI chrome (borders,
pickers, completion menu, cmdline, pills) reads the live **Noctalia** wallpaper
palette and tmux accent overrides so the editor blends right into the rest of
my desktop.

## Structure

```
nvim/
├── init.lua                         # entry point: loads LSP, highlights, and lazy.nvim
├── lazy-lock.json                   # pinned plugin versions
├── .luarc.json                      # lua_ls workspace config for editing these files
└── lua/
    ├── config/
    │   ├── lazy.lua                 # lazy.nvim bootstrap, leaders (<Space>, \) & module imports
    │   ├── options.lua              # editor options, indentation, search, VimTeX settings
    │   ├── keymaps.lua              # global keybindings
    │   ├── autocmds.lua             # autocmds (e.g. automatic Java package boilerplate)
    │   ├── lsp.lua                  # LSP server configs (lua_ls, pyright+mise, clangd, luau_lsp, bashls, texlab, vhdl_ls)
    │   ├── highlights.lua           # custom highlight overrides
    │   └── noctalia.lua             # live Noctalia palette + tmux accent sync for UI chrome
    └── plugins/
        ├── colorscheme.lua          # OneDark Pro (code syntax highlighting)
        ├── telescope.lua            # Telescope fuzzy finder
        ├── file-browser.lua         # telescope-file-browser extension
        ├── git/
        │   └── git.lua              # Neogit (<leader>gg) + Diffview
        ├── latex/
        │   ├── plugins/             # VimTeX (latexmk + lualatex + zathura)
        │   └── snippets.lua         # custom LaTeX snippets for LuaSnip
        ├── lsp/
        │   ├── mason_lsp.lua        # Mason + mason-lspconfig (auto-installs LSP servers)
        │   ├── mason_tools.lua      # mason-tool-installer (formatters & CLI tools)
        │   ├── blink.lua            # blink.cmp autocompletion
        │   ├── formatter.lua        # conform.nvim formatting rules
        │   └── java/                # nvim-java + jdtls (lazy-loaded on Java files)
        ├── ui/
        │   ├── treesitter.lua       # nvim-treesitter parsers & highlighting
        │   ├── incline.lua          # floating filename/status pill per window
        │   ├── indent.lua           # indent guides
        │   └── colorizer.lua        # inline hex/color previews
        └── utils/
            ├── lua-snip.lua         # LuaSnip snippet engine (with jsregexp)
            ├── autopairs.lua        # auto-closing brackets & quotes
            ├── comment.lua          # smart commenting + ts-context-commentstring
            ├── flash.lua            # fast jump/motion navigation
            ├── harpoon.lua          # quick file bookmarks
            ├── tmux-navigator.lua   # seamless navigation across Neovim splits & Tmux panes
            ├── noice.lua            # modernized cmdline, messages & notifications
            ├── snacks.lua           # Snacks UI utilities
            ├── mini.lua             # mini.nvim modules
            ├── mdviewer.lua         # Markdown preview
            ├── matlab.lua           # MATLAB support
            ├── treesj.lua           # split/join code blocks via Treesitter
            └── profiler.lua         # startup & plugin profiling
```

## LSPs & Formatters

Installed automatically by Mason on first run:
- **LSP servers**: `lua_ls`, `pyright` (auto-detects `.venv` and `mise` Python), `clangd`, `luau_lsp`, `bashls`, `texlab`, `vhdl_ls`, and `jdtls` (via `nvim-java`).
- **Formatters (`conform.nvim`)**: `stylua` (Lua), `clang-format` (C/C++), `black` (Python), `shfmt` (Shell), `google-java-format` (Java).

## System Dependencies

On Arch / CachyOS (already covered by `~/dotfiles/system/pkglist-core-deps.txt`):

```bash
sudo pacman -S --needed neovim git base-devel clang cmake gcc go jdk-openjdk \
  lua luarocks nodejs npm python pyright ripgrep fd fzf tree-sitter-cli \
  unzip wget curl mise
```

*(Optional for LaTeX / VimTeX: `texlive-basic`, `texlive-binextra`, `zathura`, `zathura-pdf-mupdf`.)*

## Setup

Standalone:

```bash
git clone git@github.com:andreacaldato-hub/Neovim.git ~/.config/nvim
nvim
```

Or as part of my main [`dotfiles`](https://github.com/andreacaldato-hub/dotfiles) repo:

```bash
~/dotfiles/install.sh
```

On first launch:
1. **lazy.nvim** bootstraps itself and installs every plugin locked in `lazy-lock.json`.
2. **Mason** pulls the configured LSPs and formatters.
3. UI chrome picks up the active Noctalia palette automatically (and falls back cleanly if Noctalia isn't installed).
