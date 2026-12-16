# Neovim

Configurazione modulare di **Neovim** in Lua gestita con **lazy.nvim**, LSP
nativo + **Mason**, completamento con **blink.cmp**, formattazione con
**conform.nvim**, integrazione Git con **Neogit** e sincronizzazione live dei
colori dell'interfaccia con la palette di **Noctalia** (mantenendo **OneDark
Pro** per il syntax highlighting del codice).

## Struttura

```
nvim/
├── init.lua                         # entrypoint: carica config.lsp, config.highlights e config.lazy
├── lazy-lock.json                   # versioni bloccate dei plugin (lazy.nvim)
├── .luarc.json                      # configurazione lua_ls per lo sviluppo della config
└── lua/
    ├── config/
    │   ├── lazy.lua                 # bootstrap lazy.nvim, leader keys (<Space>, \) e import moduli
    │   ├── options.lua              # opzioni editor, indentazione, ricerca, VimTeX
    │   ├── keymaps.lua              # keymap globali
    │   ├── autocmds.lua             # autocomandi (es. boilerplate package Java automatico)
    │   ├── lsp.lua                  # configurazione server LSP (lua_ls, pyright+mise, clangd, luau_lsp, bashls, texlab, vhdl_ls)
    │   ├── highlights.lua           # override highlight groups custom
    │   └── noctalia.lua             # sincronizza UI chrome (bordi, picker, menu) con palette Noctalia + tmux
    └── plugins/
        ├── colorscheme.lua          # OneDark Pro (syntax highlighting)
        ├── telescope.lua            # fuzzy finder Telescope
        ├── file-browser.lua         # telescope-file-browser
        ├── git/
        │   └── git.lua              # Neogit (<leader>gg) + Diffview
        ├── latex/
        │   ├── plugins/             # VimTeX (latexmk + lualatex + zathura)
        │   └── snippets.lua         # snippet LaTeX personalizzati per LuaSnip
        ├── lsp/
        │   ├── mason_lsp.lua        # Mason + mason-lspconfig (auto-install server LSP)
        │   ├── mason_tools.lua      # mason-tool-installer (stylua, clang-format, black, shfmt, google-java-format)
        │   ├── blink.lua            # completamento automatico blink.cmp
        │   ├── formatter.lua        # conform.nvim (formattazione per linguaggio)
        │   └── java/                # nvim-java + jdtls (caricato su filetype java)
        ├── ui/
        │   ├── treesitter.lua       # nvim-treesitter (syntax & parser)
        │   ├── incline.lua          # status pill flottante per finestra
        │   ├── indent.lua           # guide di indentazione
        │   └── colorizer.lua        # anteprima inline codici colore
        └── utils/
            ├── lua-snip.lua         # motore snippet LuaSnip (+ jsregexp)
            ├── autopairs.lua        # chiusura automatica parentesi/virgolette
            ├── comment.lua          # commenti intelligenti + ts-context-commentstring
            ├── flash.lua            # navigazione rapida nel buffer
            ├── harpoon.lua          # bookmark rapidi tra file
            ├── tmux-navigator.lua   # navigazione fluida tra split Neovim e pannelli Tmux
            ├── noice.lua            # UI moderna per cmdline, messaggi e notifiche
            ├── snacks.lua           # utility UI Snacks
            ├── mini.lua             # moduli mini.nvim
            ├── mdviewer.lua         # anteprima Markdown
            ├── matlab.lua           # supporto MATLAB
            ├── treesj.lua           # split/join blocchi codice via Treesitter
            └── profiler.lua         # profilazione avvio/plugin
```

## LSP & Formatter gestiti automaticamente

- **LSP (Mason + config nativa)**: `lua_ls`, `pyright` (con rilevamento automatico di `.venv` / `mise`), `clangd`, `luau_lsp`, `bashls`, `texlab`, `vhdl_ls`, `jdtls` (`nvim-java`).
- **Formatter (`conform.nvim`)**: `stylua` (Lua), `clang-format` (C/C++), `black` (Python), `shfmt` (Bash/Shell), `google-java-format` (Java).

## Dipendenze di sistema

Su CachyOS / Arch Linux sono già incluse in `~/dotfiles/system/pkglist-core-deps.txt`:

```bash
sudo pacman -S --needed neovim git base-devel clang cmake gcc go jdk-openjdk \
  lua luarocks nodejs npm python pyright ripgrep fd fzf tree-sitter-cli \
  unzip wget curl mise
```

*(Opzionale per LaTeX con VimTeX: `texlive-basic`, `texlive-binextra`, `zathura`, `zathura-pdf-mupdf`.)*

## Setup

Standalone:

```bash
git clone git@github.com:andreacaldato-hub/Neovim.git ~/.config/nvim
nvim
```

Oppure tramite la repo principale [`dotfiles`](https://github.com/andreacaldato-hub/dotfiles) (consigliato):

```bash
~/dotfiles/install.sh
```

Al primo avvio di `nvim`:
1. **lazy.nvim** si installa da solo e scarica tutti i plugin bloccati in `lazy-lock.json`.
2. **Mason** installa automaticamente LSP e formatter configurati.
3. I colori della UI si adattano automaticamente alla palette attiva di Noctalia (con fallback integrato se Noctalia non è presente).
