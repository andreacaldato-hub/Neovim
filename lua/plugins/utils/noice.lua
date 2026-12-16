return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
	},
	config = function()
		require("noice").setup({
			cmdline = {
				enabled = true,
				view = "cmdline_popup",
				format = {
					cmdline = { pattern = "^:", icon = " ", lang = "vim", title = " Command " },
					search_down = { kind = "search", pattern = "^/", icon = " ", lang = "regex" },
					search_up = { kind = "search", pattern = "^%?", icon = " ", lang = "regex" },
					filter = { pattern = "^:%s*!", icon = " ", lang = "bash", title = " Shell " },
					lua = {
						pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" },
						icon = " ",
						lang = "lua",
						title = " Lua ",
					},
					help = { pattern = "^:%s*he?l?p?%s+", icon = " 󰋖", title = " Help " },
				},
			},
			views = {
				cmdline_popup = {
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
					win_options = {
						winhighlight = "Normal:NoiceCmdlinePopup,FloatBorder:NoiceCmdlinePopupBorder,FloatTitle:NoiceCmdlinePopupTitle",
					},
				},
				popupmenu = {
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
					win_options = {
						winhighlight = "Normal:NoicePopupmenu,FloatBorder:NoicePopupmenuBorder,CursorLine:NoicePopupmenuSelected",
					},
				},
				confirm = {
					border = {
						style = "rounded",
						padding = { 0, 1 },
					},
					win_options = {
						winhighlight = "Normal:NoiceConfirm,FloatBorder:NoiceConfirmBorder",
					},
				},
				mini = {
					win_options = {
						winblend = 0,
						winhighlight = "Normal:NoiceMini",
					},
				},
			},
			lsp = {
				-- Noice di default intercetta l'hover di `K` e lo disegna come
				-- finestre separate (titolo + contenuto + cornice), lasciando
				-- il contenuto senza bordo visibile. Disattiviamo la gestione
				-- di noice cosi' l'hover viene reso dall'handler nativo
				-- (config.lsp) che crea una singola finestra col bordo rounded.
				hover = {
					enabled = false,
				},
				-- override markdown rendering so that **cmp** and other plugins use **Treesitter**
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
				},
			},
			presets = {
				bottom_search = true, -- use a classic bottom cmdline for search
				command_palette = true, -- position the cmdline and popupmenu together
				long_message_to_split = true, -- long messages will be sent to a split
				inc_rename = false,
				lsp_doc_border = true,
			},
		})
	end,
}
