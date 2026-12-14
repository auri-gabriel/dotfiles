local data_dir = vim.fn.has("nvim") == 1 and vim.fn.stdpath("data") .. "/site" or "~/.vim"
local plug_path = data_dir .. "/autoload/plug.vim"

if vim.fn.empty(vim.fn.glob(plug_path)) == 1 then
  vim.fn.mkdir(data_dir .. "/autoload", "p")
  vim.fn.system({
    "curl",
    "-fLo",
    plug_path,
    "--create-dirs",
    "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim",
  })

  vim.api.nvim_create_autocmd("VimEnter", {
    pattern = "*",
    callback = function()
      vim.cmd("PlugInstall --sync")
      vim.cmd("source " .. vim.fn.fnameescape(vim.env.MYVIMRC))
    end,
  })
end
