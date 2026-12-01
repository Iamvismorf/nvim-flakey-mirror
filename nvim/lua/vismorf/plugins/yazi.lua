return {
	"yazi.nvim",
	keys = {
		{
			"<C-n>",
			mode = { "n", "i" },
			function()
				if
					vim.api.nvim_get_option_value("buftype", { buf = vim.api.nvim_get_current_buf() }) ~= ""
					or vim.fn.win_gettype() ~= ""
				then
					return
				end
				require("yazi").yazi()
			end,
			desc = "Open yazi at the current file",
		},
	},
	after = function()
		require("yazi").setup({})
	end,
}
