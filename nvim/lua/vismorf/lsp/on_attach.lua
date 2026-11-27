local diagnostics_map = {
	E = "Error",
	W = "Warn",
	I = "Info",
	H = "Hint",
}
local ns = vim.api.nvim_create_namespace("loclist-hl")
vim.api.nvim_set_decoration_provider(ns, {
	on_win = function(_, winid)
		local wintype = vim.fn.win_gettype(winid)
		return wintype == "loclist"
	end,
	on_range = function(_, winid, bufnr, begin_row, _, _, _)
		local line = vim.api.nvim_buf_get_lines(bufnr, begin_row, begin_row + 1, true)[1]
		local sep = line:find(":", 1, true)
		local type = diagnostics_map[vim.fn.getloclist(winid)[begin_row + 1].type]

		if sep then
			vim.api.nvim_buf_set_extmark(bufnr, ns, begin_row, 0, {
				end_col = sep - 1,
				hl_group = "Diagnostic" .. type,
				ephemeral = true,
			})
		end
	end,
})

return function(client, bufnr)
	-- local opts = { buffer = bufnr, silent = true }
	local map = function(keys, func, desc)
		vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
	end

	-- vim.lsp.inlay_hint.enable(true)

	local fzf = require("fzf-lua")

	map("<leader>re", fzf.lsp_references, "show definition, references")
	-- map("<leader>De", vim.lsp.buf.declaration, "go to declaration")

	map("<leader>de", fzf.lsp_definitions, "show lsp definitions")

	map("<leader>i", fzf.lsp_implementations, "show lsp implementations")
	map("<leader>t", fzf.lsp_typedefs, "show lsp type definitions")
	map("<leader>rn", vim.lsp.buf.rename, "smart rename")

	-- map("<leader>di", fzf.diagnostics_document, "show  diagnostics for file") -- pass 0 as bufnr

	-- modified vim.diagnostic.setloclist()
	map("<leader>di", function()
		local diagnostics = vim.diagnostic.get(0)
		if #diagnostics == 0 then
			vim.api.nvim_echo({ { "No diagnostics", "MoreMsg" } }, false, {})
			return
		end
		local items = {}
		local fmt = "%s: |%s %d:%s| %s"

		table.sort(diagnostics, function(a, b)
			if a.severity == b.severity then
				if a.lnum == b.lnum then
					return a.col < b.col
				else
					return a.lnum < b.lnum
				end
			end
			return a.severity < b.severity
		end)

		for _, v in ipairs(diagnostics) do
			local diagnostic = {
				bufnr = v.bufnr,
				lnum = v.lnum + 1,
				end_lnum = v.end_lnum and (v.end_lnum + 1) or nil,
				col = v.col and (v.col + 1) or nil,
				end_col = v.end_col and (v.end_col + 1) or nil,
				nr = tonumber(v.code),
				text = v.message,
				type = vim.diagnostic.severity[v.severity] or "E",
				valid = 1,
			}
			table.insert(items, diagnostic)
		end

		-- local loclists = vim.fn.getwininfo()
		-- for _, v in ipairs(loclists) do
		-- 	if v.loclist == 1 then
		-- 		vim.api.nvim_win_close(v.winid, false)
		-- 	end
		-- end

		vim.fn.setloclist(0, {}, "r", {
			title = "Fuckups",
			items = items,
			quickfixtextfunc = function(info)
				local lines = {}
				local list = vim.fn.getloclist(info.winid)
				for i = info.start_idx, info.end_idx do
					local line = list[i]
					local col = tostring(line.col)
					if line.col ~= line.end_col then
						col = col .. "-" .. tostring(line.end_col)
					end

					local filename = ""
					if line.bufnr > 0 then
						filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
						if filename == "" then
							filename = "[No Name]"
						end
					end

					table.insert(lines, fmt:format(diagnostics_map[line.type], filename, line.lnum, col, line.text))
				end
				return lines
			end,
		})
		vim.cmd("botright lopen")
	end)
	-- map("<leader>b", vim.lsp.buf.hover)
	map("<leader>ca", vim.lsp.buf.code_action)
end
