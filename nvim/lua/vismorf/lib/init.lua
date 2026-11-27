local M = {}

-- remap = true means if a key you map to is itself mapped to something else, that second mapping will also trigger.
M.map = function(mode, lhs, rhs, opts)
	if type(lhs) == "table" then
		for _, keymap in ipairs(lhs) do
			vim.keymap.set(mode, keymap, rhs, opts)
		end
	else
		vim.keymap.set(mode, lhs, rhs, opts)
	end
end

return M
