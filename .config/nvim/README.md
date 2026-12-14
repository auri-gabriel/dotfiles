# Neovim Configuration

This repository contains my personal Neovim setup, including plugins, themes, and custom settings.

## Prerequisites

Before you start, make sure you have [Neovim](https://neovim.io/) installed on your system. 

## Installation

1. Clone this repository to your local machine:

`git clone https://github.com/auri-gabriel/neovim-config.git ~/.config/nvim`

2. Open Neovim and run the following command:

`:PlugInstall`


This will install all plugins listed in the `lua/config/plugins.lua` file.

After installing the plugins, run `:TreesitterInstallRecommended` to install the
Tree-sitter parsers used by this configuration.

Install the external language tools with:

```sh
./scripts/install-language-tools.sh
```

Language tooling is loaded when its executable is available on `PATH`:

- JavaScript and TypeScript: `typescript-language-server`
- Lua: `lua-language-server`
- Python: `pyright-langserver` and `ruff`
- Bash: `bash-language-server`, `shellcheck`, and `shfmt`
- YAML: `yaml-language-server`
- HTML, CSS, and JSON: VS Code language servers
- PHP: `intelephense`
- C and C++: `clangd`
- Ruby: `solargraph`
- Pug: `pug-lsp`
- ESLint: `eslint_d` and the ESLint language server
- Optional prose checking: `ltex-ls` or `ltex-ls-plus`
- Bash UX: `ble.sh` provides fish-like autosuggestions and syntax highlighting
- Java: `jdtls` and Java 25 or later
- Rust: `rust-analyzer`, `cargo`, and `rustfmt`
- Formatting: `prettier`, `rustfmt`, and optionally `google-java-format`

## Customization

Feel free to use this repository as a starting point for your own Neovim setup. You can customize it to fit your needs by modifying the `init.lua` file or by adding your own plugins.

## Acknowledgements

- [Neovim](https://neovim.io/) - A refactor of Vim
- [vim-plug](https://github.com/junegunn/vim-plug) - A minimalist Vim plugin manager

## Contributing

If you have any suggestions or improvements, feel free to open an issue or a pull request.
