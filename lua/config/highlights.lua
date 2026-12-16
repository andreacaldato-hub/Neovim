-- ─── Custom highlight overrides (Noctalia UI Chrome Sync) ────────────────────
-- Syncs all Neovim UI chrome (borders, pickers, completion menu, cmdline,
-- search, selection, gutters, indent guides, notifications) to the live
-- Noctalia palette used by tmux & tmux-sessionizer, while preserving OneDark
-- Pro for code syntax highlighting.

local noctalia = require("config.noctalia")
noctalia.setup()

local function apply_highlights()
	local p = noctalia.get()
	local hl = function(group, opts)
		vim.api.nvim_set_hl(0, group, opts)
	end

	-- ── Core transparency & window chrome (mirrors Alacritty + tmux) ──────────
	local prev_normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
	local normal_fg = prev_normal.fg or p.fg
	hl("Normal", { fg = normal_fg, bg = "NONE" })
	hl("NormalNC", { fg = normal_fg, bg = "NONE" })
	hl("SignColumn", { bg = "NONE" })
	hl("FoldColumn", { fg = p.outline, bg = "NONE" })
	hl("EndOfBuffer", { fg = p.bg, bg = "NONE" })
	hl("WinSeparator", { fg = p.outline, bg = "NONE" })
	hl("VertSplit", { fg = p.outline, bg = "NONE" })
	hl("ColorColumn", { bg = p.subtle_bg })
	hl("Folded", { fg = p.muted, bg = p.surface })

	-- Floating windows (mirrors tmux popups & rounded borders)
	hl("NormalFloat", { fg = p.fg, bg = "NONE" })
	hl("FloatBorder", { fg = p.outline, bg = "NONE" })
	hl("FloatTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("FloatFooter", { fg = p.muted, bg = "NONE" })

	-- Keep code blocks inside LSP hover/signature floats readable instead of green
	hl("@markup.raw", { fg = normal_fg, bg = "NONE" })
	hl("@text.literal", { fg = normal_fg, bg = "NONE" })

	-- ── Line numbers & cursor ─────────────────────────────────────────────────
	hl("LineNr", { fg = p.linenr, bg = "NONE" })
	hl("LineNrAbove", { fg = p.outline, bg = "NONE" })
	hl("LineNrBelow", { fg = p.outline, bg = "NONE" })
	hl("CursorLineNr", { fg = p.primary, bg = "NONE", bold = false })
	hl("CursorLine", { bg = "NONE" })
	hl("CursorLineSign", { bg = "NONE" })
	hl("CursorLineFold", { fg = p.secondary, bg = "NONE" })

	-- ── Selection, Search & Yank (mirrors tmux copy-mode styles) ──────────────
	hl("Visual", { bg = p.surface_alt, fg = "NONE" })
	hl("VisualNOS", { bg = p.surface, fg = "NONE" })
	hl("Search", { bg = p.surface, fg = p.secondary, bold = false })
	hl("IncSearch", { bg = p.primary, fg = p.on_primary, bold = false })
	hl("CurSearch", { bg = p.primary, fg = p.on_primary, bold = false })
	hl("Substitute", { bg = p.secondary, fg = p.on_secondary, bold = false })
	hl("MatchParen", { bg = p.surface, fg = p.secondary, bold = false })
	hl("YankHighlight", { bg = p.secondary, fg = p.on_secondary, bold = false })

	-- ── Native popup menu, tabline & messages ─────────────────────────────────
	hl("Pmenu", { fg = p.fg, bg = "NONE" })
	hl("PmenuSel", { fg = p.primary, bg = p.surface, bold = false })
	hl("PmenuSbar", { bg = "NONE" })
	hl("PmenuThumb", { bg = p.outline })
	hl("TabLineFill", { bg = "NONE" })
	hl("TabLine", { fg = p.muted, bg = "NONE" })
	hl("TabLineSel", { fg = p.primary, bg = p.surface, bold = false })
	hl("WinBar", { fg = p.muted, bg = "NONE" })
	hl("WinBarNC", { fg = p.outline, bg = "NONE" })
	hl("MsgArea", { fg = p.fg, bg = "NONE" })
	hl("ModeMsg", { fg = p.secondary, bg = "NONE", bold = false })
	hl("MoreMsg", { fg = p.secondary, bg = "NONE", bold = false })
	hl("Question", { fg = p.secondary, bg = "NONE", bold = false })
	hl("ErrorMsg", { fg = p.error, bg = "NONE", bold = false })
	hl("Directory", { fg = p.secondary, bold = false })
	hl("Title", { fg = p.primary, bold = false })

	-- ── Telescope (1:1 visual parity with tmux-sessionizer fzf) ───────────────
	hl("TelescopeNormal", { fg = p.fg, bg = "NONE" })
	hl("TelescopePromptNormal", { fg = p.fg, bg = "NONE" })
	hl("TelescopeResultsNormal", { fg = p.fg, bg = "NONE" })
	hl("TelescopePreviewNormal", { fg = p.fg, bg = "NONE" })
	hl("TelescopeBorder", { fg = p.outline, bg = "NONE" })
	hl("TelescopePromptBorder", { fg = p.outline, bg = "NONE" })
	hl("TelescopeResultsBorder", { fg = p.outline, bg = "NONE" })
	hl("TelescopePreviewBorder", { fg = p.outline, bg = "NONE" })
	hl("TelescopeTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("TelescopePromptTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("TelescopeResultsTitle", { fg = p.muted, bg = "NONE" })
	hl("TelescopePreviewTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("TelescopePromptPrefix", { fg = p.secondary, bg = "NONE", bold = false })
	hl("TelescopePromptCounter", { fg = p.muted, bg = "NONE" })
	hl("TelescopeSelection", { fg = p.primary, bg = p.surface, bold = false })
	hl("TelescopeSelectionCaret", { fg = p.secondary, bg = p.surface, bold = false })
	hl("TelescopeMatching", { fg = p.secondary, bg = "NONE", bold = false })
	hl("TelescopeMultiSelection", { fg = p.secondary, bg = "NONE", bold = false })
	hl("TelescopeMultiIcon", { fg = p.secondary, bg = "NONE", bold = false })

	-- ── Snacks (Picker, Explorer, Input, Notifier) ────────────────────────────
	hl("SnacksNormal", { fg = p.fg, bg = "NONE" })
	hl("SnacksNormalNC", { fg = p.muted, bg = "NONE" })
	hl("SnacksWinBar", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksWinBarNC", { fg = p.muted, bg = "NONE" })
	hl("SnacksPicker", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerNormal", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerList", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerInput", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerPreview", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerBox", { fg = p.fg, bg = "NONE" })
	hl("SnacksPickerBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksPickerBoxBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksPickerInputBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksPickerListBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksPickerPreviewBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksPickerTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksPickerBoxTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksPickerInputTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksPickerListTitle", { fg = p.muted, bg = "NONE" })
	hl("SnacksPickerPreviewTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksPickerPrompt", { fg = p.secondary, bg = "NONE", bold = false })
	hl("SnacksPickerMatch", { fg = p.secondary, bg = "NONE", bold = false })
	hl("SnacksPickerSelected", { fg = p.secondary, bg = "NONE", bold = false })
	hl("SnacksPickerToggle", { fg = p.on_secondary, bg = p.secondary, bold = false })
	hl("SnacksPickerListCursorLine", { fg = p.primary, bg = p.surface, bold = false })
	hl("SnacksPickerPreviewCursorLine", { bg = p.surface })
	hl("SnacksPickerDir", { fg = p.muted })
	hl("SnacksPickerFile", { fg = p.fg })
	hl("SnacksPickerTotals", { fg = p.muted })
	hl("SnacksPickerIdx", { fg = p.outline })
	hl("SnacksPickerTree", { fg = p.outline })
	hl("SnacksPickerFooter", { fg = p.muted, bg = "NONE" })
	hl("SnacksInputNormal", { fg = p.fg, bg = "NONE" })
	hl("SnacksInputBorder", { fg = p.outline, bg = "NONE" })
	hl("SnacksInputTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksInputIcon", { fg = p.secondary, bg = "NONE", bold = false })
	hl("SnacksNotifierInfo", { fg = p.fg, bg = "NONE" })
	hl("SnacksNotifierWarn", { fg = p.fg, bg = "NONE" })
	hl("SnacksNotifierError", { fg = p.fg, bg = "NONE" })
	hl("SnacksNotifierDebug", { fg = p.muted, bg = "NONE" })
	hl("SnacksNotifierTrace", { fg = p.muted, bg = "NONE" })
	hl("SnacksNotifierBorderInfo", { fg = p.outline, bg = "NONE" })
	hl("SnacksNotifierBorderWarn", { fg = p.outline, bg = "NONE" })
	hl("SnacksNotifierBorderError", { fg = p.error, bg = "NONE" })
	hl("SnacksNotifierBorderDebug", { fg = p.outline, bg = "NONE" })
	hl("SnacksNotifierBorderTrace", { fg = p.outline, bg = "NONE" })
	hl("SnacksNotifierTitleInfo", { fg = p.primary, bg = "NONE", bold = false })
	hl("SnacksNotifierIconInfo", { fg = p.secondary, bg = "NONE", bold = false })
	hl("SnacksNotifierTitleError", { fg = p.error, bg = "NONE", bold = false })
	hl("SnacksNotifierIconError", { fg = p.error, bg = "NONE", bold = false })
	hl("SnacksNotifierFooterInfo", { fg = p.muted, bg = "NONE" })
	hl("SnacksNotifierFooterWarn", { fg = p.muted, bg = "NONE" })
	hl("SnacksNotifierFooterError", { fg = p.muted, bg = "NONE" })

	-- ── Blink.cmp (mirrors tmux context menus & fzf selection) ────────────────
	hl("BlinkCmpMenu", { fg = p.fg, bg = "NONE" })
	hl("BlinkCmpMenuBorder", { fg = p.outline, bg = "NONE" })
	hl("BlinkCmpMenuSelection", { fg = p.primary, bg = p.surface, bold = false })
	hl("BlinkCmpLabel", { fg = p.fg, bg = "NONE" })
	hl("BlinkCmpLabelMatch", { fg = p.secondary, bg = "NONE", bold = false, nocombine = true })
	hl("BlinkCmpLabelDescription", { fg = p.muted, bg = "NONE" })
	hl("BlinkCmpLabelDetail", { fg = p.muted, bg = "NONE" })
	hl("BlinkCmpLabelDeprecated", { fg = p.muted, bg = "NONE", strikethrough = true })
	hl("BlinkCmpSource", { fg = p.outline, bg = "NONE" })
	hl("BlinkCmpKind", { fg = p.secondary, bg = "NONE" })
	hl("BlinkCmpDoc", { fg = p.fg, bg = "NONE" })
	hl("BlinkCmpDocBorder", { fg = p.outline, bg = "NONE" })
	hl("BlinkCmpDocSeparator", { fg = p.outline, bg = "NONE" })
	hl("BlinkCmpSignatureHelp", { fg = p.fg, bg = "NONE" })
	hl("BlinkCmpSignatureHelpBorder", { fg = p.outline, bg = "NONE" })
	hl("BlinkCmpGhostText", { fg = p.outline, bg = "NONE", italic = true })

	-- ── Noice.nvim (mirrors tmux command prompt & centered pills) ─────────────
	hl("NoiceCmdline", { fg = p.fg, bg = "NONE" })
	hl("NoiceCmdlinePopup", { fg = p.fg, bg = "NONE" })
	hl("NoiceCmdlinePopupBorder", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupBorderCmdline", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupBorderSearch", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupBorderLua", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupBorderFilter", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupBorderHelp", { fg = p.outline, bg = "NONE" })
	hl("NoiceCmdlinePopupTitle", { fg = p.primary, bg = "NONE", bold = false })
	hl("NoiceCmdlinePopupTitleCmdline", { fg = p.primary, bg = "NONE", bold = false })
	hl("NoiceCmdlinePopupTitleSearch", { fg = p.primary, bg = "NONE", bold = false })
	hl("NoiceCmdlinePopupTitleLua", { fg = p.primary, bg = "NONE", bold = false })
	hl("NoiceCmdlinePopupTitleHelp", { fg = p.primary, bg = "NONE", bold = false })
	hl("NoiceCmdlineIcon", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoiceCmdlineIconCmdline", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoiceCmdlineIconSearch", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoiceCmdlineIconLua", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoiceCmdlineIconHelp", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoicePopup", { fg = p.fg, bg = "NONE" })
	hl("NoicePopupBorder", { fg = p.outline, bg = "NONE" })
	hl("NoicePopupmenu", { fg = p.fg, bg = "NONE" })
	hl("NoicePopupmenuBorder", { fg = p.outline, bg = "NONE" })
	hl("NoicePopupmenuSelected", { fg = p.primary, bg = p.surface, bold = false })
	hl("NoicePopupmenuMatch", { fg = p.secondary, bg = "NONE", bold = false })
	hl("NoiceConfirm", { fg = p.fg, bg = "NONE" })
	hl("NoiceConfirmBorder", { fg = p.outline, bg = "NONE" })
	hl("NoiceMini", { fg = p.fg, bg = p.surface })
	hl("NoiceFormatProgressDone", { fg = p.on_secondary, bg = p.secondary, bold = false })
	hl("NoiceFormatProgressTodo", { fg = p.muted, bg = p.surface })

	-- ── Indent-Blankline, Flash, LSP & Diagnostics ────────────────────────────
	hl("IblIndent", { fg = p.guide, nocombine = true })
	hl("IblWhitespace", { fg = p.guide, nocombine = true })
	hl("IblScope", { fg = p.scope, nocombine = true })

	hl("FlashBackdrop", { fg = p.outline })
	hl("FlashMatch", { fg = p.secondary, bg = p.surface, bold = false })
	hl("FlashCurrent", { fg = p.on_secondary, bg = p.secondary, bold = false })
	hl("FlashLabel", { fg = p.on_primary, bg = p.primary, bold = false })

	hl("LspInlayHint", { fg = p.outline, bg = "NONE", italic = true })
	hl("DiagnosticError", { fg = p.error })
	hl("DiagnosticSignError", { fg = p.error, bg = "NONE" })
	hl("DiagnosticVirtualTextError", { fg = p.error, bg = "NONE", italic = true })
	hl("DiagnosticVirtualTextWarn", { bg = "NONE", italic = true })
	hl("DiagnosticVirtualTextInfo", { fg = p.secondary, bg = "NONE", italic = true })
	hl("DiagnosticVirtualTextHint", { fg = p.muted, bg = "NONE", italic = true })
	hl("DiagnosticFloatingError", { fg = p.error, bg = "NONE" })

	-- ── Plugin UIs (Lazy, Mason) ──────────────────────────────────────────────
	hl("LazyNormal", { fg = p.fg, bg = "NONE" })
	hl("LazyButton", { fg = p.fg, bg = p.surface })
	hl("LazyButtonActive", { fg = p.on_primary, bg = p.primary, bold = false })
	hl("LazyH1", { fg = p.on_primary, bg = p.primary, bold = false })
	hl("LazyH2", { fg = p.secondary, bold = false })
	hl("LazySpecial", { fg = p.secondary })
	hl("MasonNormal", { fg = p.fg, bg = "NONE" })
	hl("MasonHeader", { fg = p.on_primary, bg = p.primary, bold = false })
	hl("MasonHighlight", { fg = p.secondary })
	hl("MasonHighlightBlockBold", { fg = p.on_secondary, bg = p.secondary, bold = false })
end

local group = vim.api.nvim_create_augroup("NoctaliaHighlights", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
	group = group,
	pattern = "*",
	callback = apply_highlights,
})

vim.api.nvim_create_autocmd("User", {
	group = group,
	pattern = "NoctaliaReload",
	callback = apply_highlights,
})

-- Suppress LSP progress spam
vim.lsp.handlers["$/progress"] = function() end
