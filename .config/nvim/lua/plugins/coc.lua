vim.opt.encoding = "utf-8"
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.updatetime = 300
vim.opt.signcolumn = "yes"

local coc = vim.cmd
coc([[inoremap <silent><expr> <TAB> coc#pum#visible() ? coc#pum#next(1) : CheckBackspace() ? "\<Tab>" : coc#refresh()]] )
coc([[inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"]])
coc([[inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"]])

function _G.CheckBackspace()
  local col = vim.fn.col(".") - 1
  return col == 0 or vim.fn.getline("."):sub(col, col):match("%s") ~= nil
end

coc([[inoremap <silent><expr> <c-space> coc#refresh()]])
coc([[nmap <silent><nowait> [g <Plug>(coc-diagnostic-prev)]])
coc([[nmap <silent><nowait> ]g <Plug>(coc-diagnostic-next)]])
coc([[nmap <silent><nowait> gd <Plug>(coc-definition)]])
coc([[nmap <silent><nowait> gy <Plug>(coc-type-definition)]])
coc([[nmap <silent><nowait> gi <Plug>(coc-implementation)]])
coc([[nmap <silent><nowait> gr <Plug>(coc-references)]])

function _G.ShowDocumentation()
  if vim.fn["CocAction"]("hasProvider", "hover") then
    vim.fn["CocActionAsync"]("doHover")
  else
    vim.api.nvim_feedkeys("K", "in", false)
  end
end

vim.keymap.set("n", "K", "<Cmd>call ShowDocumentation()<CR>", { silent = true, noremap = true })
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.fn["CocActionAsync"]("highlight")
  end,
})

coc([[nmap <leader>rn <Plug>(coc-rename)]])
coc([[xmap <leader>f <Plug>(coc-format-selected)]])
coc([[nmap <leader>f <Plug>(coc-format-selected)]])
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "typescript", "json" },
  callback = function()
    vim.bo.formatexpr = "CocAction('formatSelected')"
  end,
})
coc([[xmap <leader>a <Plug>(coc-codeaction-selected)]])
coc([[nmap <leader>a <Plug>(coc-codeaction-selected)]])
coc([[nmap <leader>ac <Plug>(coc-codeaction-cursor)]])
coc([[nmap <leader>as <Plug>(coc-codeaction-source)]])
coc([[nmap <leader>qf <Plug>(coc-fix-current)]])
coc([[nmap <silent> <leader>re <Plug>(coc-codeaction-refactor)]])
coc([[xmap <silent> <leader>r <Plug>(coc-codeaction-refactor-selected)]])
coc([[nmap <silent> <leader>r <Plug>(coc-codeaction-refactor-selected)]])
coc([[nmap <leader>cl <Plug>(coc-codelens-action)]])
coc([[xmap if <Plug>(coc-funcobj-i)]])
coc([[omap if <Plug>(coc-funcobj-i)]])
coc([[xmap af <Plug>(coc-funcobj-a)]])
coc([[omap af <Plug>(coc-funcobj-a)]])
coc([[xmap ic <Plug>(coc-classobj-i)]])
coc([[omap ic <Plug>(coc-classobj-i)]])
coc([[xmap ac <Plug>(coc-classobj-a)]])
coc([[omap ac <Plug>(coc-classobj-a)]])

coc([[nnoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"]])
coc([[nnoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"]])
coc([[inoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(1)\<cr>" : "\<Right>"]])
coc([[inoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(0)\<cr>" : "\<Left>"]])
coc([[vnoremap <silent><nowait><expr> <C-f> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"]])
coc([[vnoremap <silent><nowait><expr> <C-b> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"]])
coc([[nmap <silent> <C-s> <Plug>(coc-range-select)]])
coc([[xmap <silent> <C-s> <Plug>(coc-range-select)]])

vim.api.nvim_create_user_command("Format", function()
  vim.fn["CocActionAsync"]("format")
end, {})
vim.api.nvim_create_user_command("Fold", function(args)
  vim.fn["CocAction"]("fold", unpack(args.fargs))
end, { nargs = "?" })
vim.api.nvim_create_user_command("OR", function()
  vim.fn["CocActionAsync"]("runCommand", "editor.action.organizeImport")
end, {})

for key, command in pairs({ a = "diagnostics", e = "extensions", c = "commands", o = "outline" }) do
  vim.keymap.set("n", "<Space>" .. key, "<Cmd>CocList " .. command .. "<CR>", { silent = true, nowait = true })
end
vim.keymap.set("n", "<Space>s", "<Cmd>CocList -I symbols<CR>", { silent = true, nowait = true })
vim.keymap.set("n", "<Space>j", "<Cmd>CocNext<CR>", { silent = true, nowait = true })
vim.keymap.set("n", "<Space>k", "<Cmd>CocPrev<CR>", { silent = true, nowait = true })
vim.keymap.set("n", "<Space>p", "<Cmd>CocListResume<CR>", { silent = true, nowait = true })
