local dap_ok, dap = pcall(require, "dap")
local ui_ok, dapui = pcall(require, "dapui")
if not dap_ok then
  return
end

if ui_ok then
  dapui.setup()
  dap.listeners.after.event_initialized["dapui_config"] = function()
    dapui.open()
  end
  dap.listeners.before.event_terminated["dapui_config"] = function()
    dapui.close()
  end
  dap.listeners.before.event_exited["dapui_config"] = function()
    dapui.close()
  end
end

local map = vim.keymap.set
map("n", "<F7>", dap.continue, { silent = true, desc = "Debug continue" })
map("n", "<F8>", dap.step_over, { silent = true, desc = "Debug step over" })
map("n", "<F9>", dap.toggle_breakpoint, { silent = true, desc = "Toggle breakpoint" })
map("n", "<leader>du", dapui and dapui.toggle or dap.continue, { silent = true, desc = "Toggle debug UI" })
