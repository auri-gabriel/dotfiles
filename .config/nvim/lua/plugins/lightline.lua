vim.g.lightline = {
  colorscheme = "jellybeans",
  active = {
    left = {
      { "mode", "paste" },
      { "gitbranch", "readonly", "filename", "modified" },
    },
  },
  component_function = {
    gitbranch = "FugitiveHead",
  },
}

vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "DiagnosticChanged" }, {
  callback = function()
    vim.fn["lightline#update"]()
  end,
})
