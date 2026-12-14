vim.api.nvim_create_user_command("CreateFile", function(args)
  local current_dir = vim.fn.expand("%:p:h")
  local file_path = current_dir .. "/" .. args.args
  if vim.fn.filereadable(file_path) == 1 then
    vim.api.nvim_echo({ { 'File "' .. args.args .. '" already exists.' } }, false, {})
  else
    vim.fn.system({ "touch", file_path })
    vim.api.nvim_echo({ { 'File "' .. args.args .. '" created successfully.' } }, false, {})
  end
end, { nargs = 1 })

local function open_current_directory(command)
  local current_directory = vim.fn.fnamemodify(vim.fn.expand("%:p"), ":h")
  vim.cmd(command .. " " .. vim.fn.fnameescape(current_directory))
end

vim.api.nvim_create_user_command("OpenFileDirectoryInTab", function()
  open_current_directory("tabe")
end, {})
vim.api.nvim_create_user_command("OpenFileDirectoryInSplit", function()
  open_current_directory("sp")
end, {})
