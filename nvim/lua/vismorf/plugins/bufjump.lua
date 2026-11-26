-- todo: shit is stashed
-- todo: fork this because "bufferswitch". Fix onSuccess
-- motherfucker, don't delete this again
vim.api.nvim_create_autocmd("VimEnter", {
	callback = function()
		vim.cmd.clearjumps()
	end,
})
vim.keymap.set("n", "<S-k>", function()
	local win_info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
	if win_info.quickfix ~= 1 then
		require("bufjump").forward()
	end
end)
vim.keymap.set("n", "<S-j>", function()
	local win_info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
	if win_info.quickfix ~= 1 then
		require("bufjump").backward()
	end
end)

return {
	"bufjump.nvim",
	event = "DeferredUIEnter",
	after = function()
		require("bufjump").setup({
			-- forward_key = "<C-.>",
			-- backward_key = "<C-,>",
			-- forward_key = "<S-k>",
			-- backward_key = "<S-j>",
			forward_key = false,
			backward_key = false,
			forward_same_buf_key = "<M-.>",
			backward_same_buf_key = "<M-,>",
		})
	end,
}
