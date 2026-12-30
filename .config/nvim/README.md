# Neovim Configuration

This repository contains my personal Neovim setup, including plugins, themes, and custom settings.

## Prerequisites

Before you start, make sure you have [Neovim](https://neovim.io/) installed on your system. 

## Installation

1. Clone this repository to your local machine:

`git clone https://github.com/auri-gabriel/neovim-config.git ~/.config/nvim`

2. Open Neovim. The configuration bootstraps `lazy.nvim` and installs the
   plugins listed in `lua/config/plugins.lua` automatically.

Use `:Lazy` to inspect plugin status and `:Lazy sync` to update plugins.

After installing the plugins, run `:TreesitterInstallRecommended` to install the
Tree-sitter parsers used by this configuration.

Install the external language tools with:

```sh
./scripts/install-language-tools.sh
```

The installer updates user-level tools to their latest releases. It installs
system packages with the distribution package manager. If root access is not
available, install the system packages separately and run:

```sh
SKIP_SYSTEM_PACKAGES=1 ./scripts/install-language-tools.sh
```

Verify the executable tools with:

```sh
./scripts/verify-language-tools.sh
```

Language tooling is loaded when its executable is available on `PATH`:

- JavaScript and TypeScript: TypeScript's native `tsc --lsp` server
- Lua: `lua-language-server`
- Python: `pyright-langserver` and `ruff`
- Perl: `perlnavigator` with the system `perl` interpreter
- Bash: `bash-language-server`, `shellcheck`, and `shfmt`
- YAML: `yaml-language-server`
- HTML, CSS, and JSON: VS Code language servers
- PHP: `intelephense`
- C and C++: `clangd`
- Pug: `pug-lsp`
- ESLint: `eslint_d` and the ESLint language server
- Optional prose checking: `ltex-ls-plus`
- Java: `jdtls` and Java 25 or later
- Rust: `rust-analyzer`, `cargo`, `rustfmt`, and `codelldb`
- Formatting: `prettier`, `rustfmt`, and optionally `google-java-format`

## Customization

Feel free to use this repository as a starting point for your own Neovim setup. You can customize it to fit your needs by modifying the `init.lua` file or by adding your own plugins.

LanguageTool prose checking is enabled in Brazilian Portuguese by default. Use
`:LanguageToolLanguage english` or `:LanguageToolLanguage portuguese` to switch
languages. Use `:LanguageToolDisable` to turn it off, and
`:LanguageToolEnable` to turn it on again.

## Start or resume a project

Press `Super+Enter` to return to the main tmux session. Run `task now` or
press `Ctrl+Space`, then `Shift+F`. Press any key to close the popup.
You see the most recently changed pending task with `+now`. To see one
project, run `task project:Thesis now`.

1. If you see `No matches.`, choose one small action. For example, run
   `task add project:Thesis +now "Compare the two definitions on page 7"`.
   For an existing task, replace `<id>` with its number in `task <id> modify +now`.
2. If the project is closed, run `proj` to select its directory, then `v` to
   open Neovim. Press `Space q r` if you have a saved session.
3. Start the action. If other panes distract you, press `Ctrl+Space`, then
   `z` to zoom the current pane. Repeat to restore the layout.

### Capture a thought or get unstuck

In Neovim Normal mode, press `Space w c` and type a line in the active
project's Vimwiki page under `~/vimwiki/projects/`. For example, write
“The two sources define risk differently.” Press `Esc`, then `ZZ` to save
the note and return to your work.

The page name comes from Neovim's current working directory. If you get stuck,
press `Space w r` instead. It adds four prompts for the goal, blocker, missing
information, and smallest step. Fill in what helps.

`Space w n` opens today's note. `Space w d` opens the diary index. The wiki
can sync through Git. Keep confidential material in approved tools.

### Stop when you choose

- For an optional pause cue, run `sleep 15m && notify-send -u low "Pause or continue?"`
  in a spare shell. Use `Ctrl+C` there to cancel it.
- Leave `+now` on an unfinished action. If the next step changed, run
  `task <id> modify "Check the example on page 8"`. Use `task <id> done` to
  finish or `task <id> modify -now` to set it aside.
- Save your files. Use `Space q s` to save the editor layout. Press
  `Ctrl+Space`, then `d` to detach from tmux and leave your terminals running.

The `nag=` setting in `~/.taskrc` silences Taskwarrior's urgency reminder
for all projects. It leaves task rankings and due dates in place.

## Software engineering workflow

- `<Space>lf`: format the current buffer.
- `<Space>ca`: show LSP code actions for the current location.
- `K`: show LSP hover documentation.
- `<Space>x`: save the current shebang file and make it executable.
- `<Space>p`: save and run the current executable shebang file in a terminal split.
- `<Space>xx`: toggle diagnostics with Trouble.
- `[d` and `]d`: move to the previous or next diagnostic.
- `<Space>tn`: run the nearest test; `<Space>tf`: run tests in the current file; `<Space>tt`: toggle the test summary.
- `<Space>or`: run a project task with Overseer; `<Space>ot`: toggle the task list.
- `:ProjectCheck`: run the detected project test command in a terminal split.
- `-`: open the Oil file browser.
- Use `Space q s` and `Space q r` to save and restore a project session.
- `<Space>gd`: open a Git diff; `<Space>gh`: open file history.
- `:checkhealth`: inspect Neovim and plugin health.

Test adapters and debugger configurations activate only when their external tools are installed. Use `:Lazy sync` after changing the plugin list.

## Acknowledgements

- [Neovim](https://neovim.io/) - A refactor of Vim
- [lazy.nvim](https://github.com/folke/lazy.nvim) - A modern Neovim plugin manager

## Contributing

If you have any suggestions or improvements, feel free to open an issue or a pull request.
