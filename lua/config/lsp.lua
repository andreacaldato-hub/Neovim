-- ─── LSP configuration ─────────────────────────────────────────────────────────

-- Custom filetype detection
vim.filetype.add({
	filename = {
		[".bashrc"] = "bash",
		[".zshrc"] = "zsh",
	},
})

-- ─── Keymaps on LSP attach ─────────────────────────────────────────────────────
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(event)
		local opts = { buffer = event.buf }

		vim.keymap.set("n", "K", function()
			vim.lsp.buf.hover({ border = "rounded" })
		end, opts)

		-- gd/gD/gr/gi/gI/gy/gai/gao sono gestiti globalmente dalle Snacks
		-- pickers (lua/plugins/utils/snacks.lua) con output a lista+preview.
		-- Non li ridefiniamo qui per non oscurarli: il buffer-local `gr` senza
		-- nowait causava attesa, perche' `gr` e' prefisso dei comandi registri
		-- built-in (gra, grr, grt, ...).
		vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
		vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

		-- Diagnostic popup (<leader>e) with an explicit rounded border
		vim.keymap.set("n", "<leader>e", function()
			vim.diagnostic.open_float({ border = "rounded" })
		end, opts)

		vim.keymap.set("n", "[d", function()
			vim.diagnostic.jump({ count = -1, float = true })
		end, opts)
		vim.keymap.set("n", "]d", function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, opts)
	end,
})

-- ─── Diagnostic display ────────────────────────────────────────────────────────
vim.diagnostic.config({
	virtual_text = {
		spacing = 3,
		prefix = "●",
		source = "if_many",
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚",
			[vim.diagnostic.severity.WARN] = "󰀪",
			[vim.diagnostic.severity.INFO] = "󰋽",
			[vim.diagnostic.severity.HINT] = "󰌶",
		},
	},
	underline = true,
	severity_sort = true,
	update_in_insert = false,
	float = {
		border = "rounded",
		source = "if_many",
		header = "",
		prefix = " ● ",
	},
})

-- ─── Rounded borders per-call ─────────────────────────────────────────────────
-- Da Neovim 0.11+ i handler globali (es. vim.lsp.handlers["textDocument/hover"])
-- non vengono piu' usati da |vim.lsp.buf.hover()|: il bordo va passato come
-- opzione direttamente nella chiamata (vedi il keymap di K qui sopra).

-- ─── Environment & performance ─────────────────────────────────────────────────
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH
vim.lsp.log.set_level("off")
-- NOTE: `updatetime` is set in config/options.lua (50ms)

-- ─── LSP server definitions ────────────────────────────────────────────────────
vim.lsp.config("lua_ls", {
	cmd = { "lua-language-server" },
	filetypes = { "lua" },
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
		},
	},
})

vim.lsp.config("vhdl_ls", {
	cmd = { "vhdl_ls" },
	filetypes = { "vhdl" },
})

vim.lsp.config("pyright", {
	cmd = { "pyright-langserver", "--stdio" },
	filetypes = { "python" },
	root_markers = {
		"pyrightconfig.json",
		"pyproject.toml",
		"setup.py",
		"setup.cfg",
		"requirements.txt",
		"Pipfile",
		"mise.toml",
		".mise.toml",
		".git",
	},
	settings = {
		python = {
			analysis = {
				autoSearchPaths = true,
				useLibraryCodeForTypes = true,
				diagnosticMode = "openFilesOnly",
			},
		},
	},
	before_init = function(_, config)
		local root = config.root_dir
		local python_path = nil

		if root then
			for _, venv in ipairs({ ".venv", "venv" }) do
				local candidate = root .. "/" .. venv .. "/bin/python"
				if vim.fn.executable(candidate) == 1 then
					python_path = candidate
					break
				end
			end
		end

		if not python_path and vim.env.VIRTUAL_ENV then
			local candidate = vim.env.VIRTUAL_ENV .. "/bin/python"
			if vim.fn.executable(candidate) == 1 then
				python_path = candidate
			end
		end

		if not python_path and root and vim.fn.executable("mise") == 1 then
			local res = vim.system({ "mise", "-C", root, "which", "python" }, { text = true }):wait()
			if res.code == 0 and res.stdout then
				local candidate = vim.trim(res.stdout)
				if candidate ~= "" and vim.fn.executable(candidate) == 1 then
					python_path = candidate
				end
			end
		end

		if python_path then
			config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
				python = { pythonPath = python_path },
			})
		end
	end,
})

vim.lsp.config("bashls", {
	cmd = { "bash-language-server" },
	filetypes = { "sh", "bash", "zsh" },
})

vim.lsp.config("clangd", {
	cmd = { "clangd" },
	filetypes = { "c", "cpp" },
})

vim.lsp.config("luau_lsp", {
	cmd = {
		"luau-lsp",
		"lsp",
		"--definitions=" .. vim.fn.expand("~/.roblox/globalTypes.d.luau"),
		"--docs=" .. vim.fn.expand("~/.roblox/en-us.json"),
	},
	filetypes = { "luau" },
	-- root_markers resolve the workspace root per-buffer (searching upward),
	-- unlike root_dir = vim.fs.root(0, ...) which is evaluated once at load time.
	root_markers = { ".git", ".luaurc", "default.project.json" },
	settings = {
		["luau-lsp"] = {
			platform = {
				type = "roblox",
			},
		},
	},
})

vim.lsp.config("texlab", {
	cmd = { "texlab" },
	filetypes = { "tex" },
})

-- ─── Enable the configured LSP servers ─────────────────────────────────────────
vim.lsp.enable({ "lua_ls", "pyright", "clangd", "luau_lsp", "bashls", "texlab", "vhdl_ls" })
