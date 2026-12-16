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

local function current_script_path()
  local path = vim.fn.expand("%:p")
  if path == "" or vim.bo.buftype ~= "" then
    vim.notify("The current buffer is not a file", vim.log.levels.ERROR)
    return
  end

  if vim.fn.filereadable(path) ~= 1 then
    vim.notify("The current file does not exist: " .. path, vim.log.levels.ERROR)
    return
  end

  local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] or ""
  if not first_line:match("^#!%s*%S+") then
    vim.notify("The current file does not have a shebang", vim.log.levels.ERROR)
    return
  end

  return path
end

local function make_current_script_executable()
  vim.cmd("write")
  local path = current_script_path()
  if not path then
    return
  end

  local result = vim.system({ "chmod", "+x", path }):wait()
  if result.code ~= 0 then
    vim.notify(result.stderr ~= "" and result.stderr or "chmod failed", vim.log.levels.ERROR)
    return
  end

  vim.notify("Executable: " .. path)
end

local function run_current_script()
  vim.cmd("write")
  local path = current_script_path()
  if not path then
    return
  end

  if vim.fn.executable(path) ~= 1 then
    vim.notify("The current file is not executable; use <leader>x first", vim.log.levels.ERROR)
    return
  end

  vim.cmd("botright 15split")
  local buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(0, buffer)
  vim.api.nvim_buf_set_name(buffer, "Run " .. vim.fn.fnamemodify(path, ":t"))
  vim.fn.termopen({ path }, { cwd = vim.fn.fnamemodify(path, ":h") })
  vim.cmd("startinsert")
end

vim.api.nvim_create_user_command("MakeCurrentScriptExecutable", make_current_script_executable, {
  desc = "Save the current shebang file and make it executable",
})

vim.api.nvim_create_user_command("RunCurrentScript", run_current_script, {
  desc = "Save and run the current executable shebang file",
})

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

vim.api.nvim_create_user_command("ServiceRoot", function()
  local root = vim.fs.root(0, { "pom.xml", "mvnw", "build.gradle", "gradlew" })
  if not root then
    vim.notify("No service project found from the current buffer", vim.log.levels.WARN)
    return
  end

  vim.cmd("tcd " .. vim.fn.fnameescape(root))
  vim.notify("Service root: " .. root)
end, { desc = "Set the current service as the tab root" })
