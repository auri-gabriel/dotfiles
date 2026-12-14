vim.g.lightline = {
  colorscheme = "jellybeans",
  active = {
    left = {
      { "mode", "paste" },
      { "cocstatus", "gitbranch", "readonly", "filename", "modified" },
    },
  },
  component_function = {
    cocstatus = "coc#status",
    gitbranch = "FugitiveHead",
  },
}

vim.api.nvim_create_autocmd("User", {
  pattern = { "CocStatusChange", "CocDiagnosticChange" },
  callback = function()
    vim.fn["lightline#update"]()
  end,
})
