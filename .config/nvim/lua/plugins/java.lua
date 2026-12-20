local lsp = require("plugins.lsp")
local java_group = vim.api.nvim_create_augroup("java_language_server", { clear = true })

local function workspace_name(root)
  return root:gsub("[^%w%-]", "_")
end

local function java_source_root(root)
  local source_root = root .. "/src/main/java"
  return vim.fn.isdirectory(source_root) == 1 and source_root or root
end

local function java_lsp_action(buffer, action)
  return function()
    if #vim.lsp.get_clients({ bufnr = buffer, name = "jdtls" }) == 0 then
      vim.notify("JDTLS is still starting; try again in a moment", vim.log.levels.WARN)
      return
    end

    action()
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = java_group,
  pattern = "java",
  callback = function(args)
    -- Prefer the nearest build root so a service inside a monorepo gets its
    -- own JDTLS workspace. Use the repository root only when no build marker
    -- exists above the current buffer.
    local build_root = vim.fs.root(args.buf, {
      "pom.xml",
      "mvnw",
      "build.gradle",
      "build.gradle.kts",
      "settings.gradle",
      "settings.gradle.kts",
      "gradlew",
    })
    local root = build_root or vim.fs.root(args.buf, { ".git" })
    if not root then
      return
    end

    vim.keymap.set("n", "<leader>ss", java_lsp_action(args.buf, vim.lsp.buf.document_symbol), {
      buffer = args.buf,
      silent = true,
      desc = "Search file symbols",
    })
    vim.keymap.set("n", "<leader>sw", java_lsp_action(args.buf, vim.lsp.buf.workspace_symbol), {
      buffer = args.buf,
      silent = true,
      desc = "Search service symbols",
    })
    vim.keymap.set("n", "K", java_lsp_action(args.buf, lsp.show_hover), {
      buffer = args.buf,
      silent = true,
      desc = "Show Java documentation",
    })

    if vim.fn.executable("jdtls") == 0 then
      vim.notify("JDTLS executable was not found", vim.log.levels.WARN)
      return
    end

    local workspace_dir = vim.fn.stdpath("data")
      .. "/jdtls-workspaces/"
      .. workspace_name(root)

    require("jdtls").start_or_attach({
      cmd = { "jdtls", "-data", workspace_dir },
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

    vim.keymap.set("n", "<leader>jp", function()
      local source_root = java_source_root(root)
      if vim.fn.exists(":Oil") == 2 then
        vim.cmd("Oil " .. vim.fn.fnameescape(source_root))
      else
        vim.cmd("edit " .. vim.fn.fnameescape(source_root))
      end
    end, { buffer = args.buf, silent = true, desc = "Browse Java packages" })

    vim.keymap.set("n", "<leader>jr", function()
      vim.cmd("tcd " .. vim.fn.fnameescape(root))
      vim.notify("Service root: " .. root)
    end, { buffer = args.buf, silent = true, desc = "Set service as tab root" })

    vim.keymap.set("n", "<leader>jc", function()
      vim.cmd("ProjectCheck")
    end, { buffer = args.buf, silent = true, desc = "Test current service" })
  end,
})
