-- Use the existing fzf.vim commands and their previews.
vim.keymap.set("n", "<leader>ff", "<cmd>Files<cr>", { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", "<cmd>Rg<cr>", { desc = "Search text" })
