vim.cmd([[filetype plugin on
syntax on]])

vim.g.vimwiki_list = {
  {
    path = vim.fn.expand("~/vimwiki/"),
    syntax = "markdown",
    ext = ".md",
  },
}
vim.g.vimwiki_key_mappings = { all_maps = 0 }
vim.g.vimwiki_table_mappings = 0
vim.g.vimwiki_folding = ""
vim.g.vimwiki_global_ext = 0

-- Keep the project directory when entering or saving a dated diary note.
local diary_dir = vim.g.vimwiki_list[1].path .. "diary/"
local projects_dir = vim.g.vimwiki_list[1].path .. "projects/"
vim.g.rooter_targets = { "!" .. diary_dir .. "????-??-??.md", "/", "*" }

local map = vim.keymap.set
map("n", "<leader>wi", "<Cmd>VimwikiIndex<CR>", { noremap = true })
map("n", "<leader>ww", "<Cmd>VimwikiFollowLink<CR>", { noremap = true })
map("n", "<leader>wb", "<Cmd>VimwikiGoBackLink<CR>", { noremap = true })
map("v", "<leader>wl", "<Cmd>VimwikiNormalizeLink<CR>", { noremap = true })
map("n", "<leader>wd", "<Cmd>VimwikiDiaryIndex<CR>", { noremap = true })
map("n", "<leader>wn", "<Cmd>VimwikiMakeDiaryNote<CR>", { noremap = true })

local function capture_in_project(lines)
  local project = vim.fn.fnamemodify(vim.fn.getcwd(), ":t"):gsub("[^%w_-]", "-")
  if project == "" then
    project = "Untitled"
  end
  local note = projects_dir .. project .. ".md"
  local listed = vim.fn.buflisted(note) == 1
  vim.fn.mkdir(projects_dir, "p")
  vim.cmd.tabedit(note)
  if vim.api.nvim_buf_get_name(0) ~= note then
    return
  end
  -- Keep new captures out of the project session. Preserve existing buffers.
  vim.bo.buflisted = listed
  local last = vim.api.nvim_buf_line_count(0)
  vim.api.nvim_buf_set_lines(0, last, last, true, lines)
  vim.api.nvim_win_set_cursor(0, { last + 1, 0 })
  vim.cmd("startinsert!")
end

map("n", "<leader>wc", function()
  capture_in_project({ "" })
end, { desc = "Capture a thought in this project's wiki page" })
map("n", "<leader>wr", function()
  capture_in_project({ "Goal: ", "Blocker:", "Missing information:", "Smallest step:" })
end, { desc = "Work through a blocker in this project's wiki page" })

local months = {
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December",
}

local function write_diary_entry(filepath)
  local date = vim.fn.fnamemodify(filepath, ":t:r")
  if not date:match("^%d%d%d%d%-%d%d%-%d%d$") then
    return
  end

  local year = date:sub(1, 4)
  local month_number = tonumber(date:sub(6, 7))
  local month_name = months[month_number]
  local index_path = diary_dir .. "diary.md"
  local link = "- [" .. date .. "](" .. date .. ")"
  if vim.fn.filereadable(index_path) == 0 then
    vim.fn.mkdir(diary_dir, "p")
    vim.fn.writefile({ "# Diary", "", "## " .. year, "", "### " .. month_name, "", link }, index_path)
    return
  end

  local lines = vim.fn.readfile(index_path)
  for _, line in ipairs(lines) do
    if line == link then
      return
    end
  end

  local year_header = "## " .. year
  local month_header = "### " .. month_name
  local year_index
  for index, line in ipairs(lines) do
    if line == year_header then
      year_index = index
      break
    end
  end

  if not year_index then
    local insertion = #lines + 1
    for index = 2, #lines - 1 do
      local existing_year = lines[index]:match("^## (%d%d%d%d)$")
      if existing_year and tonumber(year) > tonumber(existing_year) then
        insertion = index
        break
      end
    end
    vim.list_extend(lines, { "", year_header, "", month_header, "", link }, insertion - 1)
    vim.fn.writefile(lines, index_path)
    return
  end

  local next_year = #lines + 1
  for index = year_index + 1, #lines do
    if lines[index]:match("^## ") then
      next_year = index
      break
    end
  end

  local month_index
  for index = year_index + 1, next_year - 1 do
    if lines[index] == month_header then
      month_index = index
      break
    end
  end

  if not month_index then
    local insertion = year_index + 1
    if lines[insertion] == "" then
      insertion = insertion + 1
    end
    for index = year_index + 1, next_year - 1 do
      local existing_month = lines[index]:match("^### (.+)$")
      if existing_month then
        local existing_number
        for number, name in ipairs(months) do
          if name == existing_month then
            existing_number = number
            break
          end
        end
        if month_number > existing_number then
          insertion = index
          break
        end
      end
    end
    vim.list_extend(lines, { "", month_header, "", link }, insertion - 1)
    vim.fn.writefile(lines, index_path)
    return
  end

  local insertion = month_index + 1
  if lines[insertion] == "" then
    insertion = insertion + 1
  end
  for index = insertion, next_year - 1 do
    local existing_date = lines[index]:match("^%- %[(%d%d%d%d%-%d%d%-%d%d)%]")
    if existing_date then
      if date > existing_date then
        insertion = index
        break
      end
      insertion = index + 1
    elseif lines[index]:match("^###") or lines[index]:match("^##") or lines[index]:match("^#") then
      insertion = index
      break
    end
  end
  table.insert(lines, insertion, link)
  vim.fn.writefile(lines, index_path)
end

local wiki_group = vim.api.nvim_create_augroup("vimwiki_custom", { clear = true })
vim.api.nvim_create_autocmd("BufNewFile", {
  group = wiki_group,
  pattern = "~/vimwiki/diary/*.md",
  callback = function(args)
    vim.cmd("silent 0r !~/.config/nvim/scripts/generate-vimwiki-diary-template.sh " .. vim.fn.shellescape(args.file))
  end,
})
vim.api.nvim_create_autocmd("BufNewFile", {
  group = wiki_group,
  pattern = "~/vimwiki/diary/*.md",
  callback = function(args)
    write_diary_entry(vim.fn.fnamemodify(args.file, ":p"))
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  group = wiki_group,
  pattern = "vimwiki",
  callback = function()
    vim.wo.conceallevel = 2
  end,
})
