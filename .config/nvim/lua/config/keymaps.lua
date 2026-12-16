local map = vim.keymap.set
local opts = { noremap = true }

for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
  map({ "n", "i" }, key, "<Nop>", opts)
end

vim.cmd([[noremap <F5> :set list!<CR>
inoremap <F5> <C-o>:set list!<CR>
cnoremap <F5> <C-c>:set list!<CR>]])
map("n", "<leader>y", '"+y', opts)
map("v", "<leader>y", '"+y', opts)
map("n", "<leader>Y", '"+Y', opts)
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], opts)
map("v", "J", ":m '>+1<CR>gv=gv", opts)
map("v", "K", ":m '<-2<CR>gv=gv", opts)
map("n", "<leader>x", "<cmd>MakeCurrentScriptExecutable<cr>", opts)
map("n", "<leader>r", "<cmd>RunCurrentScript<cr>", opts)
map("n", "<leader><leader>", ':so <C-R>=expand("%")<CR><CR>', opts)
