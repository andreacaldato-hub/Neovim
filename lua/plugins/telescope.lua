return {
	{
		"nvim-telescope/telescope.nvim",
		version = "*",
		lazy = true,
		keys = {
			{ "<leader>ff", group = "Telescope" },
			{ "<leader>fn", group = "Telescope" },
			{ "<leader>fc", group = "Telescope" },
			{ "<leader>fF", group = "Telescope" },
			{ "<leader>fb", group = "Telescope" },
		},
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		config = function()
			local telescope = require("telescope")
			local builtin = require("telescope.builtin")
			local home = vim.fn.expand("~")

			telescope.setup({
				defaults = {
					hidden = true,
					sorting_strategy = "ascending",
					layout_strategy = "flex",
					layout_config = {
						width = 0.78,
						height = 0.68,
						horizontal = {
							prompt_position = "top",
							preview_width = 0.48,
						},
						vertical = {
							prompt_position = "top",
							mirror = true,
							preview_height = 0.48,
						},
						flex = {
							flip_columns = 115,
						},
					},
					borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
					prompt_prefix = "   ",
					selection_caret = "  ",
					entry_prefix = "  ",
					multi_icon = " ● ",
					path_display = { "truncate" },
					results_title = false,
					winblend = 0,
					buffer_previewer_maker = require("telescope.previewers").buffer_previewer_maker,
				},
			})

			telescope.load_extension("fzf")

			-- === Keymaps ===
			vim.keymap.set("n", "<leader>ff", function()
				builtin.find_files({
					prompt_title = "  Files ",
					cwd = vim.fn.getcwd(),
					hidden = true,
					file_ignore_patterns = { "^%.git/" },
				})
			end, { desc = "Find files (cwd)", silent = true })

			vim.keymap.set("n", "<leader>fn", function()
				builtin.find_files({
					prompt_title = "  Neovim Config ",
					cwd = home .. "/dotfiles/.config/nvim",
				})
			end, { desc = "Find nvim config" })

			vim.keymap.set("n", "<leader>fc", function()
				builtin.find_files({
					prompt_title = "  Dotfiles ",
					cwd = home .. "/dotfiles",
					hidden = true,
					follow = false,
					file_ignore_patterns = { "%.git/", "%.swp$", "%.bak$" },
				})
			end, { desc = "Find dotfiles" })

			vim.keymap.set("n", "<leader>fF", function()
				builtin.find_files({
					prompt_title = "  Home ",
					cwd = home,
					hidden = true,
					file_ignore_patterns = { "^%.git/" },
				})
			end, { desc = "Find home files" })

			vim.keymap.set("n", "<leader>fb", function()
				builtin.buffers({
					prompt_title = " 󰈙 Buffers ",
					sort_mru = true,
					ignore_current_buffer = true,
				})
			end, { desc = "Buffers" })
		end,
	},
}
