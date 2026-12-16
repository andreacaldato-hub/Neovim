-- ─── Noctalia Theme Sync for Neovim UI Chrome ────────────────────────────────
-- Reads the live Noctalia wallpaper palette (~/.config/noctalia/palettes/
-- wallpaper-theme-sync.json) and overlays any tmux accent overrides from
-- ~/.config/tmux/noctalia-sync.conf so Neovim's UI chrome (borders, pickers,
-- completion menu, cmdline, incline pill, search, selection) matches tmux and
-- tmux-sessionizer 1:1 while keeping OneDark Pro for code syntax highlighting.

local M = {}

local uv = vim.uv or vim.loop

local DEFAULTS = {
	primary = "#e4e6eb",
	on_primary = "#111318",
	secondary = "#a8aeb8",
	on_secondary = "#111318",
	tertiary = "#343842",
	on_tertiary = "#f5f5f7",
	surface = "#1c1e22", -- elevated container (selected rows, pills, menus)
	bg = "#0d0c0c", -- terminal base background
	fg = "#d8dae0", -- primary foreground (on_surface)
	muted = "#9fa0a5", -- muted text / metadata (on_surface_variant)
	outline = "#43474e", -- thin borders & separators (outline_variant)
	error = "#c86d6d",
	on_error = "#111318",
}

local function config_home()
	return vim.env.XDG_CONFIG_HOME or (vim.fn.expand("~") .. "/.config")
end

local function palette_json_path()
	return config_home() .. "/noctalia/palettes/wallpaper-theme-sync.json"
end

local function tmux_sync_path()
	return config_home() .. "/tmux/noctalia-sync.conf"
end

local function is_hex(val)
	return type(val) == "string" and val:match("^#%x%x%x%x%x%x$") ~= nil
end

local function read_file(path)
	local fd = uv.fs_open(path, "r", 438)
	if not fd then
		return nil
	end
	local stat = uv.fs_fstat(fd)
	if not stat or stat.size == 0 then
		uv.fs_close(fd)
		return nil
	end
	local data = uv.fs_read(fd, stat.size, 0)
	uv.fs_close(fd)
	return data
end

--- Blend two #rrggbb hex colors. alpha=0 returns c1, alpha=1 returns c2.
---@param c1 string
---@param c2 string
---@param alpha number
---@return string
function M.blend(c1, c2, alpha)
	if not is_hex(c1) or not is_hex(c2) then
		return c1
	end
	local r1, g1, b1 = tonumber(c1:sub(2, 3), 16), tonumber(c1:sub(4, 5), 16), tonumber(c1:sub(6, 7), 16)
	local r2, g2, b2 = tonumber(c2:sub(2, 3), 16), tonumber(c2:sub(4, 5), 16), tonumber(c2:sub(6, 7), 16)
	local r = math.floor(r1 + (r2 - r1) * alpha + 0.5)
	local g = math.floor(g1 + (g2 - g1) * alpha + 0.5)
	local b = math.floor(b1 + (b2 - b1) * alpha + 0.5)
	r = math.max(0, math.min(255, r))
	g = math.max(0, math.min(255, g))
	b = math.max(0, math.min(255, b))
	return string.format("#%02x%02x%02x", r, g, b)
end

local function load_from_disk()
	local p = vim.deepcopy(DEFAULTS)

	-- 1. Base palette from Noctalia wallpaper-theme-sync.json
	local raw_json = read_file(palette_json_path())
	if raw_json then
		local ok, doc = pcall(vim.json.decode, raw_json)
		if ok and type(doc) == "table" then
			local mode = vim.o.background == "light" and "light" or "dark"
			local block = doc[mode] or doc.dark or doc.light
			if type(block) == "table" then
				local map = {
					primary = block.primary,
					on_primary = block.on_primary,
					secondary = block.secondary,
					on_secondary = block.on_secondary,
					tertiary = block.tertiary,
					on_tertiary = block.on_tertiary,
					surface = block.surface_container,
					bg = block.surface,
					fg = block.on_surface,
					muted = block.on_surface_variant,
					outline = block.outline_variant,
					error = block.error,
					on_error = block.on_error,
				}
				for k, v in pairs(map) do
					if is_hex(v) then
						p[k] = v
					end
				end
			end
		end
	end

	-- 2. Overlay tmux-resolved @noctalia_* tokens (keeps 1:1 parity with tmux & sessionizer)
	local raw_tmux = read_file(tmux_sync_path())
	if raw_tmux then
		local tmux_map = {
			["@noctalia_primary"] = "primary",
			["@noctalia_on_primary"] = "on_primary",
			["@noctalia_secondary"] = "secondary",
			["@noctalia_on_secondary"] = "on_secondary",
			["@noctalia_tertiary"] = "tertiary",
			["@noctalia_on_tertiary"] = "on_tertiary",
			["@noctalia_surface"] = "surface",
			["@noctalia_fg"] = "fg",
			["@noctalia_muted"] = "muted",
			["@noctalia_outline"] = "outline",
			["@noctalia_error"] = "error",
		}
		for opt, hex in raw_tmux:gmatch('set%s+%-g%s+(@noctalia_[%w_]+)%s+"(#%x%x%x%x%x%x)"') do
			local key = tmux_map[opt]
			if key and is_hex(hex) then
				p[key] = hex
			end
		end
	end

	-- 3. Derived subtle tones for editor chrome
	p.surface_alt = M.blend(p.surface, p.outline, 0.35) -- slightly brighter selection surface
	p.subtle_bg = M.blend(p.bg, p.surface, 0.45) -- ultra-subtle colorcolumn / dim pill
	p.guide = M.blend(p.bg, p.outline, 0.42) -- faint indent guide
	p.scope = M.blend(p.outline, p.secondary, 0.35) -- active indent scope guide
	p.linenr = M.blend(p.outline, p.muted, 0.25) -- subtle line numbers

	return p
end

M.palette = load_from_disk()

function M.get()
	return M.palette
end

function M.reload()
	M.palette = load_from_disk()
	vim.api.nvim_exec_autocmds("User", { pattern = "NoctaliaReload", modeline = false })
end

-- ─── Live directory watcher (handles atomic rewrites by apply.py) ─────────────
local watchers = {}
local debounce_timer = nil

local function schedule_reload()
	if not debounce_timer then
		debounce_timer = uv.new_timer()
	end
	if not debounce_timer then
		return
	end
	debounce_timer:stop()
	debounce_timer:start(
		80,
		0,
		vim.schedule_wrap(function()
			M.reload()
		end)
	)
end

local function watch_file_in_dir(dir, target_filename)
	if vim.fn.isdirectory(dir) ~= 1 then
		return
	end
	local handle = uv.new_fs_event()
	if not handle then
		return
	end
	local ok = pcall(function()
		handle:start(dir, {}, function(err, filename)
			if err then
				return
			end
			if not filename or filename == target_filename then
				schedule_reload()
			end
		end)
	end)
	if ok then
		table.insert(watchers, handle)
	else
		handle:close()
	end
end

function M.setup()
	if #watchers == 0 then
		watch_file_in_dir(config_home() .. "/noctalia/palettes", "wallpaper-theme-sync.json")
		watch_file_in_dir(config_home() .. "/tmux", "noctalia-sync.conf")

		vim.api.nvim_create_autocmd("VimLeavePre", {
			group = vim.api.nvim_create_augroup("NoctaliaWatcherCleanup", { clear = true }),
			callback = function()
				if debounce_timer then
					debounce_timer:stop()
					debounce_timer:close()
					debounce_timer = nil
				end
				for _, h in ipairs(watchers) do
					pcall(function()
						h:stop()
						h:close()
					end)
				end
				watchers = {}
			end,
		})
	end

	vim.api.nvim_create_user_command("NoctaliaReload", function()
		M.reload()
		vim.notify("Noctalia palette reloaded", vim.log.levels.INFO, { title = "Noctalia" })
	end, { desc = "Reload Noctalia UI chrome colors" })
end

return M
