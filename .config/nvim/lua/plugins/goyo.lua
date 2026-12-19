local man_reader = false

local function goyo_enter()
  if man_reader then
    return
  end
  if vim.fn.executable("tmux") == 1 and vim.env.TMUX and #vim.env.TMUX > 0 then
    vim.cmd("silent !tmux set status off")
    vim.cmd([[silent !tmux list-panes -F '\#F' | grep -q Z || tmux resize-pane -Z]])
  end

  vim.opt.showmode = false
  vim.opt.showcmd = false
  vim.opt.scrolloff = 999
  vim.opt.wrap = true
  vim.opt.linebreak = true
  vim.opt.list = false
  vim.cmd("Limelight")
end

local function goyo_leave()
  if man_reader then
    man_reader = false
    return
  end
  if vim.fn.executable("tmux") == 1 and vim.env.TMUX and #vim.env.TMUX > 0 then
    vim.cmd("silent !tmux set status on")
    vim.cmd([[silent !tmux list-panes -F '\#F' | grep -q Z && tmux resize-pane -Z]])
  end

  vim.opt.showmode = true
  vim.opt.showcmd = true
  vim.opt.scrolloff = 5
  vim.opt.wrap = false
  vim.cmd("Limelight!")
end

vim.api.nvim_create_user_command("ManReader", function()
  if vim.bo.filetype ~= "man" then
    return
  end

  vim.cmd("setlocal nonumber norelativenumber signcolumn=no colorcolumn= nolist wrap linebreak")
  if vim.o.columns >= 84 and not vim.t.goyo_dim then
    man_reader = true
    vim.cmd("Goyo 80x100%")
  end
  vim.o.laststatus = 0
  vim.keymap.set("n", "q", "<cmd>qall<CR>", { buffer = true, silent = true })
end, { desc = "Center a standalone man pager in Goyo" })

vim.api.nvim_create_autocmd("User", {
  pattern = "GoyoEnter",
  nested = true,
  callback = goyo_enter,
})
vim.api.nvim_create_autocmd("User", {
  pattern = "GoyoLeave",
  nested = true,
  callback = goyo_leave,
})
