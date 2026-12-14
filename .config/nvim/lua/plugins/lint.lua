local ok, lint = pcall(require, "lint")
if not ok then
  return
end

lint.linters_by_ft = {
  javascript = { "eslint_d" },
  javascriptreact = { "eslint_d" },
  typescript = { "eslint_d" },
  typescriptreact = { "eslint_d" },
  sh = { "shellcheck" },
  bash = { "shellcheck" },
}

local lint_group = vim.api.nvim_create_augroup("lint_on_save", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
  group = lint_group,
  callback = function()
    lint.try_lint()
  end,
})
