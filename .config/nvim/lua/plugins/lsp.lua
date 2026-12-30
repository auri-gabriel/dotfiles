local capabilities = vim.lsp.protocol.make_client_capabilities()
local cmp_ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_ok then
  capabilities = cmp_lsp.default_capabilities(capabilities)
end

local function map(buffer, mode, lhs, rhs, description)
  vim.keymap.set(mode, lhs, rhs, { buffer = buffer, silent = true, desc = description })
end

-- Prefer the nearest language-specific project marker in a monorepo. Keep
-- .git as the fallback for projects without a more specific marker.
local root_markers = {
  tsc = { "tsconfig.json", "package.json", ".git" },
  lua_ls = { ".luarc.json", ".luarc.jsonc", "selene.toml", ".git" },
  pyright = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
  perlnavigator = { "cpanfile", "Makefile", ".git" },
  bashls = { ".git" },
  html = { "package.json", ".git" },
  cssls = { "package.json", ".git" },
  jsonls = { "package.json", ".git" },
  yamlls = { "package.json", ".git" },
  intelephense = { "composer.json", ".git" },
  eslint = { "eslint.config.js", "eslint.config.mjs", "package.json", ".git" },
  clangd = { "compile_commands.json", "compile_flags.txt", ".git" },
  pug = { "package.json", ".git" },
  ltex_plus = { ".git" },
  ltex = { ".git" },
}

local function show_hover()
  vim.lsp.buf.hover({
    border = "rounded",
    focusable = true,
  })
end

local function show_keyword_documentation()
  vim.cmd("normal! K")
end

local function on_attach(client, buffer)
  map(buffer, "n", "gd", vim.lsp.buf.definition, "Go to definition")
  map(buffer, "n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map(buffer, "n", "gi", vim.lsp.buf.implementation, "Go to implementation")
  map(buffer, "n", "gr", vim.lsp.buf.references, "List references")
  map(buffer, "n", "<leader>ss", vim.lsp.buf.document_symbol, "Search file symbols")
  map(buffer, "n", "<leader>sw", vim.lsp.buf.workspace_symbol, "Search service symbols")
  map(buffer, "n", "K", show_hover, "Show documentation")
  if vim.bo[buffer].filetype == "python" or vim.bo[buffer].filetype == "perl" then
    map(buffer, "n", "<leader>K", show_keyword_documentation, "Open keyword documentation")
  else
    pcall(vim.keymap.del, "n", "<leader>K", { buffer = buffer })
  end
  map(buffer, "n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map(buffer, { "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
  map(buffer, "n", "<leader>lf", function()
    vim.lsp.buf.format({ async = true })
  end, "Format buffer")

  if client.server_capabilities.inlayHintProvider then
    map(buffer, "n", "<leader>uh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buffer }), { bufnr = buffer })
    end, "Toggle inlay hints")
  end
end

local function enable(server, config)
  config = vim.tbl_deep_extend("force", {
    capabilities = capabilities,
    on_attach = on_attach,
    root_markers = root_markers[server] or { ".git" },
  }, config or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end

local function has_server_config(server)
  return #vim.api.nvim_get_runtime_file("lsp/" .. server .. ".lua", true) > 0
end

if has_server_config("tsc") and vim.fn.executable("tsc") == 1 then
  enable("tsc")
end

if has_server_config("lua_ls") and vim.fn.executable("lua-language-server") == 1 then
  enable("lua_ls", {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = {
          checkThirdParty = false,
          library = vim.api.nvim_get_runtime_file("", true),
        },
        telemetry = { enable = false },
      },
    },
  })
end

if has_server_config("pyright") and vim.fn.executable("pyright-langserver") == 1 then
  enable("pyright", {
    settings = {
      python = {
        analysis = {
          autoSearchPaths = true,
          diagnosticMode = "workspace",
          useLibraryCodeForTypes = true,
        },
      },
    },
  })
end

if has_server_config("perlnavigator")
	and vim.fn.executable("perlnavigator") == 1
	and vim.fn.executable("perl") == 1 then
	enable("perlnavigator", {
		settings = {
			perlnavigator = {
				perlPath = vim.fn.exepath("perl"),
				enableWarnings = true,
				perlcriticEnabled = vim.fn.executable("perlcritic") == 1,
			},
		},
	})
end

if has_server_config("bashls") and vim.fn.executable("bash-language-server") == 1 then
  enable("bashls")
end

for _, server in ipairs({
  "html", "cssls", "jsonls", "yamlls", "intelephense", "eslint", "clangd", "pug",
}) do
  local executable = {
    html = "vscode-html-language-server",
    cssls = "vscode-css-language-server",
    jsonls = "vscode-json-language-server",
    yamlls = "yaml-language-server",
    intelephense = "intelephense",
    eslint = "vscode-eslint-language-server",
    clangd = "clangd",
    pug = "pug-lsp",
  }
  local settings = {
    html = {
      html = { format = { wrapLineLength = 120, templating = true } },
    },
    intelephense = {
      intelephense = { format = { braces = "allman", enable = true } },
    },
  }
  if has_server_config(server) and vim.fn.executable(executable[server]) == 1 then
    enable(server, settings[server] and { settings = settings[server] } or nil)
  end
end

local languagetool_languages = {
  english = "en-GB",
  portuguese = "pt-BR",
  ["en-GB"] = "en-GB",
  ["pt-BR"] = "pt-BR",
}

local languagetool_language = vim.g.languagetool_language or "pt-BR"
local languagetool_enabled = vim.g.languagetool_enabled ~= false
local languagetool_server

local function configure_languagetool(server)
  languagetool_server = server
  enable(server, {
    settings = { ltex = { language = languagetool_language } },
  })
end

local function stop_languagetool()
  for _, server in ipairs({ "ltex_plus", "ltex" }) do
    for _, client in ipairs(vim.lsp.get_clients({ name = server })) do
      client.stop()
    end
    vim.lsp.enable(server, false)
  end
end

local function start_languagetool()
  if not languagetool_server then
    return false
  end

  vim.lsp.config(languagetool_server, {
    settings = { ltex = { language = languagetool_language } },
  })
  vim.lsp.enable(languagetool_server, true)
  return true
end

vim.api.nvim_create_user_command("LanguageToolDisable", function()
  languagetool_enabled = false
  vim.g.languagetool_enabled = false
  stop_languagetool()
  vim.notify("LanguageTool checking disabled")
end, { desc = "Disable LanguageTool prose checking" })

vim.api.nvim_create_user_command("LanguageToolEnable", function()
  languagetool_enabled = true
  vim.g.languagetool_enabled = true
  if not start_languagetool() then
    vim.notify("LanguageTool is not installed", vim.log.levels.WARN)
    return
  end
  vim.notify("LanguageTool checking enabled (" .. languagetool_language .. ")")
end, { desc = "Enable LanguageTool prose checking" })

vim.api.nvim_create_user_command("LanguageToolToggle", function()
  if languagetool_enabled then
    vim.cmd("LanguageToolDisable")
  else
    vim.cmd("LanguageToolEnable")
  end
end, { desc = "Toggle LanguageTool prose checking" })

vim.api.nvim_create_user_command("LanguageToolLanguage", function(args)
  local language = languagetool_languages[args.args]
  if not language then
    vim.notify("Use english, portuguese, en-GB, or pt-BR", vim.log.levels.ERROR)
    return
  end

  languagetool_language = language
  vim.g.languagetool_language = language
  if languagetool_enabled then
    stop_languagetool()
    start_languagetool()
  end
  vim.notify("LanguageTool language: " .. language)
end, {
  nargs = 1,
  complete = function()
    return { "english", "portuguese", "en-GB", "pt-BR" }
  end,
  desc = "Set LanguageTool language",
})

if languagetool_enabled then
  if has_server_config("ltex_plus") and vim.fn.executable("ltex-ls-plus") == 1 then
    configure_languagetool("ltex_plus")
  elseif has_server_config("ltex") and vim.fn.executable("ltex-ls") == 1 then
    configure_languagetool("ltex")
  end
end

return {
  capabilities = capabilities,
  on_attach = on_attach,
  show_hover = show_hover,
  show_keyword_documentation = show_keyword_documentation,
}
