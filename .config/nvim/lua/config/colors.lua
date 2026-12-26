vim.opt.termguicolors = true
vim.opt.background = "dark"

require("gruvbox").setup({
	contrast = "medium",
	terminal_colors = true,
	transparent_mode = false,
	bold = true,
	italic = {
		strings = false,
		comments = true,
		operators = false,
		folds = true,
	},
})

vim.cmd.colorscheme("gruvbox")
