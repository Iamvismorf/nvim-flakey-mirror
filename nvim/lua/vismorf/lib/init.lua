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

M.RVS = {}
M.RVS.__index = M.RVS

function M.RVS:new()
	local instance = { size = 0, pos = 1, indexes = {}, data = {} }
	setmetatable(instance, M.RVS)
	return instance
end

function M.RVS:add(item)
	if not self.indexes[tostring(item)] then
		self.indexes[tostring(item)] = self.pos
		self.data[tostring(self.pos)] = item
		self.pos = self.pos + 1
		self.size = self.size + 1
	else
		self:_visit(item)
	end
end

function M.RVS:_visit(item)
	if self.data[tostring(self.pos - 1)] == item then
		return
	end
	local index = self.indexes[tostring(item)]
	local tmp = self.data[tostring(index)]
	self.data[tostring(index)] = nil
	self.data[tostring(self.pos)] = tmp
	self.indexes[tostring(item)] = self.pos
	self.pos = self.pos + 1
end

function M.RVS:pop()
	local most_recent = self.data[tostring(self.pos - 1)]
	self.indexes[tostring(most_recent)] = nil
	self.data[tostring(self.pos - 1)] = nil
	self.pos = self.pos - 1
	self.size = self.size - 1
	return most_recent
end

function M.RVS:length()
	return self.size
end

return M
