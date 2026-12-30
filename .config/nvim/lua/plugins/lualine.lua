require("lualine").setup({
	options = {
		theme = "gruvbox",
		icons_enabled = false,
		component_separators = { left = "│", right = "│" },
		section_separators = { left = "", right = "" },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = {
			"branch",
			{
				"diagnostics",
				sources = { "nvim_lsp" },
				symbols = { error = "E ", warn = "W ", info = "I ", hint = "H " },
			},
		},
		lualine_c = {
			{
				"filename",
				path = 1,
				symbols = { modified = " [+]", readonly = " [RO]" },
			},
		},
		lualine_x = { "filetype" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})
