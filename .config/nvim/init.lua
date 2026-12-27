vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Vimwiki reads the diary path and Markdown settings when the plugin loads.
require("plugins.vimwiki")
require("config.plugins")

require("config.keymaps")
require("config.colors")
require("config.appearance")
require("config.spell")
require("config.commands")
require("config.options")

require("plugins.completion")
require("plugins.lsp")
require("plugins.lint")
require("plugins.treesitter")
require("plugins.rust")
require("plugins.java")
require("plugins.formatting")
require("plugins.dap")
require("plugins.workflow")
require("plugins.emmet")
require("plugins.goyo")
require("plugins.copilot")
require("plugins.lightline")
require("plugins.indentline")
require("plugins.undotree")
