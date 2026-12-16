return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	opts = {
		indent = {
			char = "▏",
			tab_char = "▏",
			highlight = "IblIndent",
		},
		whitespace = {
			remove_blankline_trail = true,
		},
		scope = {
			enabled = true,
			char = "▏",
			show_start = false,
			show_end = false,
			highlight = "IblScope",
		},
		exclude = {
			filetypes = {
				"help",
				"lazy",
				"mason",
				"snacks_dashboard",
				"snacks_notif",
				"snacks_terminal",
				"snacks_win",
				"NeogitStatus",
			},
		},
	},
}
