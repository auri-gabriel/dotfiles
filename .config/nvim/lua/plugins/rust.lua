if vim.fn.executable("rust-analyzer") == 0 then
  return
end

local lsp = require("plugins.lsp")
vim.g.rustaceanvim = {
  server = {
    capabilities = lsp.capabilities,
    on_attach = lsp.on_attach,
    root_dir = function(bufnr)
      return vim.fs.root(bufnr, { "Cargo.toml", ".git" })
    end,
    default_settings = {
      ["rust-analyzer"] = {
        cargo = { allFeatures = true },
        check = { command = "clippy" },
        inlayHints = { bindingModeHints = { enable = true } },
      },
    },
  },
}
