vim.g.copilot_no_tab_map = true
vim.keymap.set("i", "<C-J>", function()
  return vim.fn["copilot#Accept"]("\r")
end, { expr = true, silent = true, script = true, replace_keycodes = false })
