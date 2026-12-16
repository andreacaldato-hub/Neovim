return {
	{
		"nvim-tree/nvim-web-devicons",
		opts = {},
	},
	{
		"b0o/incline.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		event = "BufReadPre",
		priority = 1200,
		config = function()
			local devicons = require("nvim-web-devicons")
			local noctalia = require("config.noctalia")

			local GENERIC_NAMES = {
				["init.lua"] = true,
				["index.js"] = true,
				["index.ts"] = true,
				["index.tsx"] = true,
				["index.jsx"] = true,
				["mod.rs"] = true,
				["main.rs"] = true,
				["main.go"] = true,
				["main.py"] = true,
				["__init__.py"] = true,
				["Makefile"] = true,
			}

			local function get_diagnostic_labels(buf, p, focused)
				local counts = vim.diagnostic.count(buf)
				local errors = counts[vim.diagnostic.severity.ERROR] or 0
				local warns = counts[vim.diagnostic.severity.WARN] or 0
				if errors == 0 and warns == 0 then
					return {}
				end

				local res = { { " │ ", guifg = p.outline } }
				if errors > 0 then
					table.insert(res, {
						"󰅚 " .. errors .. (warns > 0 and " " or ""),
						guifg = focused and p.error or p.muted,
					})
				end
				if warns > 0 then
					table.insert(res, {
						"󰀪 " .. warns,
						guifg = focused and "#e5c07b" or p.muted,
					})
				end
				return res
			end

			require("incline").setup({
				window = {
					padding = 0,
					margin = { horizontal = 1, vertical = 0 },
					placement = { horizontal = "right", vertical = "top" },
				},
				hide = {
					cursorline = "focused_win",
				},
				render = function(props)
					local p = noctalia.get()
					local focused = props.focused
					local fullpath = vim.api.nvim_buf_get_name(props.buf)
					local filename = vim.fn.fnamemodify(fullpath, ":t")
					if filename == "" then
						filename = "[No Name]"
					end

					local parent = nil
					if GENERIC_NAMES[filename] and fullpath ~= "" then
						local dir = vim.fn.fnamemodify(fullpath, ":h:t")
						if dir ~= "" and dir ~= "." then
							parent = dir .. "/"
						end
					end

					local ft_icon = devicons.get_icon(filename, nil, { default = true })
					local modified = vim.bo[props.buf].modified
					local pill_bg = focused and p.surface or p.subtle_bg

					local res = {
						" ",
						ft_icon and {
							ft_icon .. " ",
							guifg = focused and p.secondary or p.outline,
						} or "",
						parent and {
							parent,
							guifg = focused and p.muted or p.outline,
						} or "",
						{
							filename,
							guifg = focused and p.primary or p.muted,
							gui = modified and "italic" or nil,
						},
						modified and {
							" ●",
							guifg = focused and p.secondary or p.outline,
						} or "",
					}

					for _, item in ipairs(get_diagnostic_labels(props.buf, p, focused)) do
						table.insert(res, item)
					end

					table.insert(res, " ")
					res.guibg = pill_bg
					return res
				end,
			})

			vim.api.nvim_create_autocmd("User", {
				group = vim.api.nvim_create_augroup("NoctaliaInclineSync", { clear = true }),
				pattern = "NoctaliaReload",
				callback = function()
					pcall(require("incline").refresh)
				end,
			})
		end,
	},
}
