local languages = {
  "bash", "c", "cpp", "css", "html", "javascript", "typescript", "tsx", "json",
  "java", "rust", "python", "ruby", "php", "pug", "toml", "yaml", "markdown",
  "markdown_inline", "lua", "vim", "vimdoc",
}

local treesitter_group = vim.api.nvim_create_augroup("treesitter_highlighting", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = treesitter_group,
  pattern = languages,
  callback = function()
    pcall(vim.treesitter.start)
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo.foldmethod = "expr"
  end,
})

vim.api.nvim_create_user_command("TreesitterInstallRecommended", function()
  local ok, treesitter = pcall(require, "nvim-treesitter")
  if not ok then
    vim.notify("Install nvim-treesitter first", vim.log.levels.ERROR)
    return
  end
  treesitter.install(languages)
end, {})
