vim.opt.termguicolors = true

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local result = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_err_writeln("Could not clone lazy.nvim:\n" .. result)
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    dir = "/home/aurigabriel/Projects/compass.nvim",
    name = "compass.nvim",
    config = function()
      require("compass").setup()
    end,
  },
  { "nvim-lualine/lualine.nvim", lazy = false },
  { "dart-lang/dart-vim-plugin", lazy = false },
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate", lazy = false },
  { "neovim/nvim-lspconfig", lazy = false },
  { "hrsh7th/nvim-cmp", lazy = false },
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-path",
  "hrsh7th/cmp-cmdline",
  { "L3MON4D3/LuaSnip", lazy = false },
  "saadparwaiz1/cmp_luasnip",
  "rafamadriz/friendly-snippets",
  { "mfussenegger/nvim-jdtls", lazy = false },
  { "mrcjkb/rustaceanvim", version = "^6", lazy = false },
  { "stevearc/conform.nvim", lazy = false },
  { "rcarriga/nvim-dap-ui", lazy = false, dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } },
  { "folke/which-key.nvim", lazy = false },
  { "folke/trouble.nvim", lazy = false, dependencies = { "nvim-tree/nvim-web-devicons" } },
  { "stevearc/oil.nvim", lazy = false, dependencies = { "nvim-tree/nvim-web-devicons" } },
  { "stevearc/overseer.nvim", lazy = false },
  { "rmagatti/auto-session", lazy = false },
  { "sindrets/diffview.nvim", lazy = false, dependencies = { "nvim-lua/plenary.nvim" } },
  {
    "nvim-neotest/neotest",
    lazy = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-neotest/nvim-nio",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "rouge8/neotest-rust",
      "haydenmeade/neotest-jest",
    },
  },
  { "mfussenegger/nvim-lint", lazy = false },
  "ledger/vim-ledger",
  "airblade/vim-rooter",
  "junegunn/fzf",
  "junegunn/fzf.vim",
  "tpope/vim-fugitive",
  { "lewis6991/gitsigns.nvim", lazy = false },
  { "ellisonleao/gruvbox.nvim", lazy = false },
  "mattn/emmet-vim",
  "tpope/vim-surround",
  {
    "chrisgrieser/nvim-spider",
    config = function()
      local spider = require("spider")
      spider.setup({ skipInsignificantPunctuation = false })

      for _, motion in ipairs({ "w", "e", "b", "ge" }) do
        vim.keymap.set({ "n", "o", "x" }, motion, function()
          spider.motion(motion)
        end, { silent = true, desc = "Move by subword (" .. motion .. ")" })
      end
    end,
  },
  "lervag/vimtex",
  "vimpostor/vim-lumen",
  "vimwiki/vimwiki",
  "junegunn/goyo.vim",
  "junegunn/limelight.vim",
  "dhruvasagar/vim-table-mode",
  "godlygeek/tabular",
  "mbbill/undotree",
  "tpope/vim-commentary",
  "norcalli/nvim-colorizer.lua",
  "airblade/vim-gitgutter",
  "metakirby5/codi.vim",
  "pangloss/vim-javascript",
  "MaxMEllon/vim-jsx-pretty",
  "jwalton512/vim-blade",
  "Yggdroot/indentLine",
  "kblin/vim-fountain",
  "digitaltoad/vim-pug",
  "nelsyeung/twig.vim",
  { "mfussenegger/nvim-dap", lazy = false },
}, {
  defaults = { lazy = false },
  install = { missing = true },
  checker = { enabled = false },
  change_detection = { notify = false },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "scss",
  callback = function()
    vim.opt_local.iskeyword:append("@-@")
  end,
})
