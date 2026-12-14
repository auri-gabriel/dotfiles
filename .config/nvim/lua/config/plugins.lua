vim.opt.termguicolors = true

vim.cmd([[call plug#begin('~/.local/share/nvim/plugged')

Plug 'itchyny/lightline.vim'
Plug 'dart-lang/dart-vim-plugin'
Plug 'dense-analysis/ale'
Plug 'neoclide/coc.nvim', {'branch': 'release'}
Plug 'ledger/vim-ledger'
Plug 'airblade/vim-rooter'
Plug 'junegunn/fzf', { 'dir': '~/.fzf', 'do': './install --all' }
Plug 'junegunn/fzf.vim'
Plug 'tpope/vim-fugitive'
Plug 'lewis6991/gitsigns.nvim'
Plug 'ellisonleao/gruvbox.nvim'
Plug 'mattn/emmet-vim'
Plug 'tpope/vim-surround'
Plug 'lervag/vimtex'
Plug 'vimpostor/vim-lumen'
Plug 'vimwiki/vimwiki'
Plug 'junegunn/goyo.vim'
Plug 'junegunn/limelight.vim'
Plug 'dhruvasagar/vim-table-mode'
Plug 'godlygeek/tabular'
Plug 'mbbill/undotree'
Plug 'tpope/vim-commentary'
Plug 'norcalli/nvim-colorizer.lua'
Plug 'airblade/vim-gitgutter'
Plug 'metakirby5/codi.vim'
Plug 'pangloss/vim-javascript'
Plug 'MaxMEllon/vim-jsx-pretty'
Plug 'jwalton512/vim-blade'
Plug 'Yggdroot/indentLine'
Plug 'kblin/vim-fountain'
Plug 'digitaltoad/vim-pug'
Plug 'nelsyeung/twig.vim'
Plug 'mfussenegger/nvim-dap'

call plug#end()
autocmd FileType scss setl iskeyword+=@-@
]])
