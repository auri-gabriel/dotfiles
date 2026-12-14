local function goyo_enter()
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
