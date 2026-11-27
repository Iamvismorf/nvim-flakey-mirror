-- todo: keybinds for cnext, cprev <c-,>/<c-.>
-- remap = true means if a key you map to is itself mapped to something else, that second mapping will also trigger.
local map = function(mode, lhs, rhs, opts)
	if type(lhs) == "table" then
		for _, keymap in ipairs(lhs) do
			vim.keymap.set(mode, keymap, rhs, opts)
		end
	else
		vim.keymap.set(mode, lhs, rhs, opts)
	end
end
local group = vim.api.nvim_create_augroup("cmdwindow", {})

-- highlights from %s not available
-- sadge not planned see: https://github.com/neovim/neovim/issues/30340#event-27478325978
map("n", { ":", ";" }, "q:i")
map("n", "<esc>", function()
	local win_info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
	if vim.fn.getcmdwintype() ~= "" or win_info.quickfix == 1 then
		vim.cmd.close()
	elseif vim.v.hlsearch == 1 then
		vim.cmd.noh()
	end
end)
vim.api.nvim_create_autocmd({ "CmdwinEnter", "VimResized" }, {
	group = group,
	callback = function()
		if vim.fn.getcmdwintype() == "" then
			return
		end

		vim.api.nvim_win_set_config(0, {
			relative = "laststatus",
			width = vim.o.columns,
			height = vim.o.cmdwinheight,
			col = 0,
			row = 0,
		})
	end,
})

vim.keymap.set("n", "]l", function()
	vim.cmd("silent! keepjumps " .. vim.v.count1 .. "lnext")
end)
vim.keymap.set("n", "]q", function()
	vim.cmd("silent! keepjumps " .. vim.v.count1 .. "cnext")
end)
map("n", ">", function()
	if vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 then
		return "]l" --lnext
	end
	return ">"
end, { expr = true, remap = true })

vim.keymap.set("n", "[l", function()
	vim.cmd("silent! keepjumps " .. vim.v.count1 .. "lprev")
end)
vim.keymap.set("n", "[q", function()
	vim.cmd("silent! keepjumps " .. vim.v.count1 .. "cprev")
end)
map("n", "<", function()
	if vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 then
		return "[l" --lprev
	end
	return "<"
end, { expr = true, remap = true })

map("n", "<leader>o", "]<space>", { remap = true })
map("n", "<leader>O", "[<space>", { remap = true })

-- map("n", "<leader><leader>", "<C-^>") -- last focused buffer
map({ "n", "v", "x" }, "<leader>y", '"+y')
map({ "n", "v", "x" }, "<leader>Y", '"+Y', { remap = true })
map({ "n", "v", "x" }, "<leader>d", '"+d')
map({ "n", "v", "x" }, "<leader>D", '"+D')
map("n", "<leader>cc", "gcc", { remap = true })
map("v", "<leader>c", "gc", { remap = true })

map("n", { "ZZ", "<C-e>", "<C-y>", "<C-z>" }, "<nop>")

map("n", "<leader>x", function()
	require("snacks").bufdelete.delete()
end)

map("n", "j", function()
	return vim.v.count1 > 1 and ("m`" .. vim.v.count1 .. "j") or "j"
end, { expr = true })
map("n", "k", function()
	return vim.v.count1 > 1 and ("m`" .. vim.v.count1 .. "k") or "k"
end, { expr = true })

map({ "n", "v", "i" }, "<C-h>", "<esc><C-w>h")
map({ "n", "v", "i" }, "<C-j>", "<esc><C-w>j")
map({ "n", "v", "i" }, "<C-k>", "<esc><C-w>k")
map({ "n", "v", "i" }, "<C-l>", "<esc><C-w>l")

-- map("n", "H", "Hzz")
-- map("n", "L", "Lzz")

vim.cmd("cnoremap <c-k> <c-p>")
vim.cmd("cnoremap <c-j> <c-n>")

map({ "n", "v" }, "<leader>w", function()
	if
		vim.diagnostic.config().virtual_text --[[ and vim.diagnostic.config().underline  ]]
	then
		vim.diagnostic.config({
			-- virtual_lines = false,
			virtual_text = false,
			-- underline = false,
		})
	else
		vim.diagnostic.config({
			-- virtual_text = { source = "if_many" },
			virtual_text = true,
			-- virtual_lines = true,
			-- underline = true,
		})
	end
end)
