-- ─── Defaults ───────────────────────────────────────────────────────────────────
-- Keymaps are automatically loaded on the VeryLazy event
local opts = { noremap = true, silent = true }
local map = vim.keymap.set

-- Disable the default <Space> mapping
map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- ─── Delete / Change (black hole register) ──────────────────────────────────────
-- Send deletes/changes to the black hole register so nothing lands in the #0 register
map({ "n", "v" }, "d", '"_d')
map({ "n", "v" }, "D", '"_D')
map({ "n", "v" }, "c", '"_c')
map({ "n", "v" }, "C", '"_C')
map({ "n", "v" }, "x", '"_x')
map({ "n", "v" }, "X", '"_X')

-- ─── Paste ───────────────────────────────────────────────────────────────────────
-- Extract lines from a register for inline (characterwise) pasting:
-- strips any trailing newline (e.g. from yy / V / v$ / external copy) and, for
-- a single line yanked linewise, trims outer indentation so pasting inside ""
-- lands cleanly inside the quotes instead of on a new line.
local function get_inline_lines(reg)
	local regtype = vim.fn.getregtype(reg)
	local lines = vim.fn.getreg(reg, 1, true)
	if #lines == 0 then
		return nil
	end
	if regtype == "V" or (#lines > 1 and lines[#lines] == "") then
		if lines[#lines] == "" then
			table.remove(lines)
		end
		if regtype == "V" and #lines == 1 then
			lines[1] = vim.trim(lines[1])
		end
	end
	if #lines == 0 then
		return nil
	end
	return lines
end

-- Normal mode: <leader>p / <leader>P always paste inline (characterwise),
-- even if the yanked text was linewise (yy / V) or ended with a newline (v$).
-- Regular p / P keep native Vim behavior (e.g. yy -> p pastes a new line).
local function paste_inline(after)
	local reg = vim.v.register ~= "" and vim.v.register or "+"
	local lines = get_inline_lines(reg)
	if not lines then
		return
	end
	vim.api.nvim_put(lines, "c", after, true)
end

map("n", "<leader>p", function()
	paste_inline(true)
end, { desc = "Paste inline after cursor" })

map("n", "<leader>P", function()
	paste_inline(false)
end, { desc = "Paste inline before cursor" })

-- Visual mode: replace selection without overwriting the clipboard.
-- Respects the active visual mode:
--   - v (charwise, e.g. vi"): pastes inline (strips linewise newline/indent)
--   - V (linewise) / <C-v> (blockwise): native P (preserves register)
local function visual_paste()
	local mode = vim.fn.mode()
	local reg = vim.v.register ~= "" and vim.v.register or "+"
	if mode ~= "v" then
		vim.cmd('normal! "' .. reg .. "P")
		return
	end

	local regtype = vim.fn.getregtype(reg)
	local raw = vim.fn.getreg(reg, 1, true)
	local needs_inline = regtype == "V" or (#raw > 1 and raw[#raw] == "")
	if not needs_inline then
		vim.cmd('normal! "' .. reg .. "P")
		return
	end

	local lines = get_inline_lines(reg)
	if not lines then
		return
	end
	-- Use a temporary named register so the system clipboard (+) is never touched
	local tmp = (reg == "z") and "y" or "z"
	local saved = vim.fn.getreginfo(tmp)
	vim.fn.setreg(tmp, lines, "c")
	vim.cmd('normal! "' .. tmp .. "P")
	vim.fn.setreg(tmp, saved)
end

map("x", "p", visual_paste, { desc = "Paste without yanking (inline in charwise visual)" })
map("x", "<leader>p", visual_paste, { desc = "Paste without yanking (inline in charwise visual)" })

-- ─── Misc ───────────────────────────────────────────────────────────────────────
map("n", "J", "mzJ`z") -- join line, keep cursor position
map("n", "Q", "<nop>") -- disable Ex mode
map("n", "<Esc>", "<cmd>noh<CR>")
map("n", "n", "nzzzv", opts) -- center search results
map("n", "N", "Nzzzv", opts)
map("n", "<C-d>", "<C-d>zz", opts) -- center half-page jumps
map("n", "<C-u>", "<C-u>zz", opts)
map("n", "<C-s>", "<cmd>w<CR>", opts) -- save file
map("n", "<C-q>", "<cmd>q!<CR>", opts) -- quit without saving

-- ─── Buffers ────────────────────────────────────────────────────────────────────
map("n", "<Tab>", ":bnext<CR>", opts)
map("n", "<S-Tab>", ":bprevious<CR>", opts)
map("n", "<leader>x", ":bd!<CR>", opts) -- close buffer (no prompt)

-- ─── Window management ──────────────────────────────────────────────────────────
map("n", "<leader>v", "<C-w>v", opts) -- vertical split
map("n", "<leader>o", "<C-w>s", opts) -- horizontal split
map("n", "<leader>se", "<C-w>=", opts) -- equalize windows
map("n", "<leader>w", "<cmd>set wrap!<CR>", opts) -- toggle wrap

-- ─── Resize ─────────────────────────────────────────────────────────────────────
map("n", "<Up>", ":resize +2<CR>", opts)
map("n", "<Down>", ":resize -2<CR>", opts)
map("n", "<Left>", ":vertical resize -2<CR>", opts)
map("n", "<Right>", ":vertical resize +2<CR>", opts)

-- ─── Indenting (stay in visual mode) ────────────────────────────────────────────
map("v", "<", "<gv", opts)
map("v", ">", ">gv", opts)

-- ─── Move lines ─────────────────────────────────────────────────────────────────
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- ─── Tmux navigation ────────────────────────────────────────────────────────────
vim.g.tmux_navigator_no_mappings = 1
map("n", "<C-h>", ":TmuxNavigateLeft<CR>", { silent = true })
map("n", "<C-j>", ":TmuxNavigateDown<CR>", { silent = true })
map("n", "<C-k>", ":TmuxNavigateUp<CR>", { silent = true })
map("n", "<C-l>", ":TmuxNavigateRight<CR>", { silent = true })

-- ─── Terminal ───────────────────────────────────────────────────────────────────
map("t", "<Esc>", [[<C-\><C-n>]], opts)
map("t", "<leader>q", "<C-\\><C-n>:q<CR>", opts)

-- Open a horizontal tmux split in the current file's directory
local function open_tmux_split()
	local file_path = vim.fn.expand("%:p:h")
	-- list form: no shell interpolation, no need for shellescape
	vim.fn.system({ "tmux", "split-window", "-h", "-c", file_path })
end

map("n", "<leader>t", open_tmux_split, opts)

-- ─── Live server ────────────────────────────────────────────────────────────────
local live_servers = {}

local function get_port_from_dir()
	return 3000
end

-- Start a live server for the current directory
map("n", "<leader>bs", function()
	local dir = vim.fn.expand("%:p:h")
	if live_servers[dir] then
		print("Live server already running for: " .. dir)
		return
	end
	local port = get_port_from_dir()
	live_servers[dir] = port
	vim.fn.jobstart({ "live-server", "--port=" .. port, "--no-browser" }, {
		cwd = dir,
		detach = true,
		on_exit = function()
			live_servers[dir] = nil
			print("Live server stopped for: " .. dir)
		end,
	})
	print("Live server started at http://localhost:" .. port)
end, opts)

-- Open the current file in Firefox via the running live server
map("n", "<leader>b", function()
	local file = vim.fn.expand("%:t")
	local dir = vim.fn.expand("%:p:h")
	local port = live_servers[dir]
	if not port then
		print("No live server running, start with <leader>bs")
		return
	end
	vim.fn.jobstart({ "firefox", string.format("http://localhost:%d/%s", port, file) }, { detach = true })
end, opts)

-- Stop the live server for the current directory
map("n", "<leader>bx", function()
	local dir = vim.fn.expand("%:p:h")
	local port = live_servers[dir]
	if not port then
		print("No live server running for this directory.")
		return
	end
	vim.fn.jobstart({ "pkill", "-f", "live-server.*" .. port }, {
		on_exit = function()
			live_servers[dir] = nil
			print("Stopped live server on port " .. port)
		end,
	})
end, opts)

-- ─── Auto reload live server on save ────────────────────────────────────────────
vim.api.nvim_create_autocmd("BufWritePost", {
	pattern = { "*.html", "*.css", "*.js" },
	callback = function()
		local dir = vim.fn.expand("%:p:h")
		if live_servers[dir] then
			vim.fn.writefile({}, dir .. "/.reload")
		end
	end,
})

-- ─── RISCV ──────────────────────────────────────────────────────────────────────
map("n", "<leader>r", ":silent !riscv64-elf-gcc -nostdlib -nostartfiles -o %:r.elf % && qemu-riscv64 %:r.elf<CR>", opts)

-- ─── Cleanup conflicting LazyVim defaults ──────────────────────────────────────
-- Remove the LazyVim default split-to-the-right mapping, if it exists
pcall(vim.keymap.del, "n", "<leader>xs")
map("n", "<leader>?", function()
	require("telescope.builtin").keymaps({
		modes = { "n", "v", "x", "i", "o", "t" },
	})
end, { desc = "Search keymaps" })

-- Run the current MATLAB line in the matlab.nvim tmux pane
map("n", "<leader>mR", function()
	local line = vim.api.nvim_get_current_line()
	local ok, matlab_tmux = pcall(require, "matlab.tmux")
	if ok then
		matlab_tmux.run(line, true, true)
	else
		vim.notify("matlab.nvim non caricato (apri un file .m prima)", vim.log.levels.WARN)
	end
end, { desc = "Run MATLAB line" })

-- Compile and run the current C file with raylib
map("n", "<leader>cC", function()
	local file = vim.fn.expand("%")
	local output = vim.fn.expand("%:r")

	vim.cmd("!" .. string.format("gcc %s -o %s $(pkg-config --cflags --libs raylib) && ./%s", file, output, output))
end, { desc = "Compile and run current C file" })
