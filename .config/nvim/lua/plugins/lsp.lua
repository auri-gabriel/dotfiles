local capabilities = vim.lsp.protocol.make_client_capabilities()
local cmp_ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_ok then
  capabilities = cmp_lsp.default_capabilities(capabilities)
end

local function map(buffer, mode, lhs, rhs, description)
  vim.keymap.set(mode, lhs, rhs, { buffer = buffer, silent = true, desc = description })
end

local function on_attach(client, buffer)
  map(buffer, "n", "gd", vim.lsp.buf.definition, "Go to definition")
  map(buffer, "n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map(buffer, "n", "gi", vim.lsp.buf.implementation, "Go to implementation")
  map(buffer, "n", "gr", vim.lsp.buf.references, "List references")
  map(buffer, "n", "K", vim.lsp.buf.hover, "Show documentation")
  map(buffer, "n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map(buffer, { "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map(buffer, "n", "<leader>lf", function()
    vim.lsp.buf.format({ async = true })
  end, "Format buffer")

  if client.server_capabilities.inlayHintProvider then
    map(buffer, "n", "<leader>uh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buffer }), { bufnr = buffer })
    end, "Toggle inlay hints")
  end
end

local function enable(server, config)
  config = vim.tbl_deep_extend("force", {
    capabilities = capabilities,
    on_attach = on_attach,
  }, config or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end

local has_ts_config = #vim.api.nvim_get_runtime_file("lsp/ts_ls.lua", true) > 0
if has_ts_config and vim.fn.executable("typescript-language-server") == 1 then
  enable("ts_ls")
end

return {
  capabilities = capabilities,
  on_attach = on_attach,
}
