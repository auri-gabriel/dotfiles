local ok, conform = pcall(require, "conform")
if not ok then
  return
end

conform.setup({
  formatters_by_ft = {
    javascript = { "prettier", stop_after_first = true },
    javascriptreact = { "prettier", stop_after_first = true },
    typescript = { "prettier", stop_after_first = true },
    typescriptreact = { "prettier", stop_after_first = true },
    json = { "prettier", stop_after_first = true },
    yaml = { "prettier", stop_after_first = true },
    markdown = { "prettier", stop_after_first = true },
    rust = { "rustfmt" },
    java = { "google-java-format", stop_after_first = true },
    python = { "ruff_format", stop_after_first = true },
    lua = { "stylua" },
    bash = { "shfmt" },
    sh = { "shfmt" },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then
      return
    end
    return { timeout_ms = 2000, lsp_format = "fallback" }
  end,
})

vim.api.nvim_create_user_command("FormatDisable", function(args)
  vim.b[args.buf].disable_autoformat = true
end, { desc = "Disable format on save for this buffer" })

vim.api.nvim_create_user_command("FormatEnable", function(args)
  vim.b[args.buf].disable_autoformat = false
end, { desc = "Enable format on save for this buffer" })
