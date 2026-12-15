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

if vim.fn.executable("debugpy-adapter") == 1 then
  dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
  dap.configurations.python = {
    {
      type = "python",
      request = "launch",
      name = "Launch current file",
      program = "${file}",
      pythonPath = function() return vim.fn.exepath("python3") ~= "" and vim.fn.exepath("python3") or "python" end,
    },
  }
end

local codelldb = vim.fn.exepath("codelldb")
if codelldb ~= "" then
  dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = { command = codelldb, args = { "--port", "${port}" } },
  }
  local native_configuration = {
    name = "Launch executable",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  }
  dap.configurations.c = { native_configuration }
  dap.configurations.cpp = { native_configuration }
  dap.configurations.rust = { native_configuration }
end
