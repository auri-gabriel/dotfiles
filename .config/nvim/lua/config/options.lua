vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascript", "yaml", "json" },
  callback = function(args)
    vim.bo[args.buf].shiftwidth = 2
  end,
})

vim.opt.wrap = false

vim.opt.wildignore:append({
  "**/target/**",
})
