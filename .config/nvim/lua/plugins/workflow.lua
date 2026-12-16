local function map(mode, lhs, rhs, description)
  vim.keymap.set(mode, lhs, rhs, { silent = true, desc = description })
end

-- Diagnostics are useful even when no LSP is attached. Linters also publish
-- diagnostics through the same Neovim API.
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  signs = true,
  virtual_text = { source = "if_many", spacing = 2 },
  float = { border = "rounded", source = "if_many" },
})

map("n", "[d", vim.diagnostic.goto_prev, "Previous diagnostic")
map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
map("n", "<leader>e", vim.diagnostic.open_float, "Show diagnostic")
map("n", "<leader>q", vim.diagnostic.setloclist, "Diagnostics to location list")

local ok, which_key = pcall(require, "which-key")
if ok then
  which_key.setup({})
  which_key.add({
    { "<leader>b", group = "Buffer" },
    { "<leader>d", group = "Debug" },
    { "<leader>g", group = "Git" },
    { "<leader>o", group = "Overseer" },
    { "<leader>s", group = "Search/replace" },
    { "<leader>t", group = "Test/Trouble" },
  })
end

local oil_ok, oil = pcall(require, "oil")
if oil_ok then
  oil.setup({
    columns = { "icon", "permissions", "size", "mtime" },
    delete_to_trash = true,
    view_options = { show_hidden = true },
  })
  map("n", "-", "<cmd>Oil<cr>", "Open parent directory")
  map("n", "<leader>oF", "<cmd>Oil<cr>", "Open file browser")
end

local trouble_ok, trouble = pcall(require, "trouble")
if trouble_ok then
  trouble.setup({})
  map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", "Toggle diagnostics")
  map("n", "<leader>xr", "<cmd>Trouble lsp_references toggle<cr>", "Toggle references")
  map("n", "<leader>xq", "<cmd>Trouble quickfix toggle<cr>", "Toggle quickfix list")
end

local overseer_ok, overseer = pcall(require, "overseer")
if overseer_ok then
  overseer.setup({ direction = "bottom", templates = { "builtin" } })
  map("n", "<leader>or", "<cmd>OverseerRun<cr>", "Run project task")
  map("n", "<leader>ot", "<cmd>OverseerToggle<cr>", "Toggle task list")
  map("n", "<leader>oa", "<cmd>OverseerTaskAction<cr>", "Task action")
end

local session_ok, session = pcall(require, "auto-session")
if session_ok then
  session.setup({
    auto_restore = false,
    legacy_cmds = false,
    suppressed_dirs = { "/", vim.fn.expand("~") },
  })
  map("n", "<leader>qs", "<cmd>AutoSession save<cr>", "Save project session")
  map("n", "<leader>qr", "<cmd>AutoSession restore<cr>", "Restore project session")
  map("n", "<leader>qd", "<cmd>AutoSession delete<cr>", "Delete project session")
end

map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", "Open Git diff")
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", "File Git history")
map("n", "<leader>gc", "<cmd>DiffviewClose<cr>", "Close Git diff")

local neotest_ok, neotest = pcall(require, "neotest")
if neotest_ok then
  local adapters = {}

  local python_ok, python = pcall(require, "neotest-python")
  if python_ok and vim.fn.executable("pytest") == 1 then
    table.insert(adapters, python({ runner = "pytest" }))
  end

  local rust_ok, rust = pcall(require, "neotest-rust")
  if rust_ok and vim.fn.executable("cargo") == 1 then
    table.insert(adapters, rust({}))
  end

  local jest_ok, jest = pcall(require, "neotest-jest")
  if jest_ok and vim.fn.executable("jest") == 1 then
    table.insert(adapters, jest({}))
  end

  neotest.setup({ adapters = adapters })
  map("n", "<leader>tn", function() neotest.run.run() end, "Run nearest test")
  map("n", "<leader>tf", function() neotest.run.run(vim.fn.expand("%")) end, "Run file tests")
  map("n", "<leader>ts", function() neotest.run.stop() end, "Stop test")
  map("n", "<leader>to", function() neotest.output.open({ enter = true }) end, "Open test output")
  map("n", "<leader>tt", function() neotest.summary.toggle() end, "Toggle test summary")
end
