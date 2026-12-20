local capabilities = vim.lsp.protocol.make_client_capabilities()
local cmp_ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if cmp_ok then
  capabilities = cmp_lsp.default_capabilities(capabilities)
end

local function map(buffer, mode, lhs, rhs, description)
  vim.keymap.set(mode, lhs, rhs, { buffer = buffer, silent = true, desc = description })
end

local function focus_hover_window(source_buffer, attempts)
  if vim.api.nvim_get_current_buf() ~= source_buffer then
    return
  end

  local window = vim.b[source_buffer].lsp_floating_preview
  if window and vim.api.nvim_win_is_valid(window) then
    vim.api.nvim_set_current_win(window)
    return
  end

  if attempts > 0 then
    vim.defer_fn(function()
      focus_hover_window(source_buffer, attempts - 1)
    end, 25)
  end
end

local function show_hover()
  vim.lsp.buf.hover({
    border = "rounded",
    focusable = true,
    focus = true,
  })
  local source_buffer = vim.api.nvim_get_current_buf()
  vim.defer_fn(function()
    focus_hover_window(source_buffer, 40)
  end, 25)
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
  map(buffer, "n", "<leader>K", show_keyword_documentation, "Open keyword documentation")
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

if has_server_config("ltex_plus") and vim.fn.executable("ltex-ls-plus") == 1 then
  enable("ltex_plus", {
    settings = { ltex = { language = "pt-BR" } },
  })
elseif has_server_config("ltex") and vim.fn.executable("ltex-ls") == 1 then
  enable("ltex", {
    settings = { ltex = { language = "pt-BR" } },
  })
end

return {
  capabilities = capabilities,
  on_attach = on_attach,
  show_hover = show_hover,
  show_keyword_documentation = show_keyword_documentation,
}
