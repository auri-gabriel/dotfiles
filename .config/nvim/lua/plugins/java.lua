if vim.fn.executable("jdtls") == 0 then
  return
end

local lsp = require("plugins.lsp")
local java_group = vim.api.nvim_create_augroup("java_language_server", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = java_group,
  pattern = "java",
  callback = function(args)
    local root = vim.fs.root(args.buf, { "mvnw", "gradlew", "pom.xml", "build.gradle", ".git" })
    if not root then
      return
    end

    require("jdtls").start_or_attach({
      cmd = { "jdtls", "-data", vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root, ":t") },
      root_dir = root,
      capabilities = lsp.capabilities,
      on_attach = lsp.on_attach,
      settings = {
        java = {
          signatureHelp = { enabled = true },
          contentProvider = { preferred = "fernflower" },
          completion = { favoriteStaticMembers = {} },
        },
      },
    })
  end,
})
