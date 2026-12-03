return {
	"L3MON4D3/LuaSnip",
	version = "v2.*",
	event = "InsertEnter",
	build = "make install_jsregexp",
	config = function()
		require("plugins.latex.snippets")
	end,
}
