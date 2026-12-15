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

local function project_root()
  return vim.fs.root(0, {
    "package.json", "Cargo.toml", "pyproject.toml", "pytest.ini", "pom.xml", "build.gradle", "go.mod",
  }) or vim.fn.getcwd()
end

local function project_check_command(root)
  if vim.fn.filereadable(root .. "/package.json") == 1 then
    return "npm test"
  elseif vim.fn.filereadable(root .. "/Cargo.toml") == 1 then
    return "cargo test"
  elseif vim.fn.filereadable(root .. "/pyproject.toml") == 1 or vim.fn.filereadable(root .. "/pytest.ini") == 1 then
    return "pytest"
  elseif vim.fn.filereadable(root .. "/pom.xml") == 1 then
    return vim.fn.filereadable(root .. "/mvnw") == 1 and "./mvnw test" or "mvn test"
  elseif vim.fn.filereadable(root .. "/build.gradle") == 1 then
    return vim.fn.filereadable(root .. "/gradlew") == 1 and "./gradlew test" or "gradle test"
  elseif vim.fn.filereadable(root .. "/go.mod") == 1 then
    return "go test ./..."
  end
end

vim.api.nvim_create_user_command("ProjectCheck", function()
  local root = project_root()
  local command = project_check_command(root)
  if not command then
    vim.notify("No supported project test command found", vim.log.levels.WARN)
    return
  end

  vim.cmd("botright 15split")
  local buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buffer)
  vim.api.nvim_buf_set_name(buffer, "Project Check")
  vim.fn.termopen(command, { cwd = root })
  vim.cmd("startinsert")
end, { desc = "Run the project test command" })
