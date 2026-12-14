vim.g.markdown_syntax_conceal = 0
vim.g.vim_json_conceal = 0
vim.g.indentLine_setColors = 1
vim.g.indentLine_char = "┊"
vim.g.indentLine_concealcursor = ""
vim.g.indentLine_conceallevel = 2

for _, filetype in ipairs({ "man", "help" }) do
  vim.api.nvim_create_autocmd("FileType", {
    pattern = filetype,
    callback = function()
      vim.cmd("IndentLinesDisable")
    end,
  })
end
