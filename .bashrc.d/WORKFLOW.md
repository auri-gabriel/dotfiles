# Terminal workflow

Open a fresh Bash terminal. Run `bat ~/.bashrc.d/WORKFLOW.md` to read this guide.
Bash keeps vi editing, the Starship prompt and shared history. Press Esc to cancel a picker.

## Find and edit

- Ctrl-R searches command history. Ctrl-T inserts selected paths. Alt-C changes directory.
  Type `cd **` and press Tab for fuzzy completion.
- `vf` finds a file with an fd list and bat preview. Enter opens it in Neovim.
- `vs 'TODO|FIXME'` searches with ripgrep, then filters matches in fzf.
  Enter jumps to the line. Plain `vs` lists nonempty lines and can be slow in large trees.
  Use ordinary UTF-8 paths without tabs or newlines for this picker.
- In Neovim, press `\ff` for :Files or `\fg` for :Rg. Try `:Rg TODO`.
- `proj` lists zoxide history followed by folders in ~/Projects and ~/Learning.
  Use `z blog` for a direct jump or `zi` for interactive selection.

## Review and inspect

- `gbr` previews branch history and prints the chosen name without switching branches.
- `gcof` previews commits on the current branch and opens the selection with git show.
- `git diff` uses delta with Gruvbox syntax and line numbers. Press q to quit.
  Use `git --no-pager diff` for plain output. GIT_PAGER overrides the Git setting.
- `dlogs` lists Docker containers, including stopped ones. It previews 30 lines and
  prints the last 200 on selection. Logs may contain secrets.

## Commands and aliases

- `bcat main.rs` uses bat for highlighted reading. `rgi todo src` uses rg with smart case.
- `fd -e lua` finds Lua files. `git ls-files | fzf` filters tracked paths.
- `jsonpp < data.json` formats JSON with jq. `yamlpp config.yml` formats YAML with yq.
  Try `yq -o=json config.yml | jq 'keys'`.
- `tealdeer git-diff` shows examples. Refresh with `tealdeer --update`.
  The older system client still runs as `tldr`.
- Existing shortcuts include v, vi and vim for Neovim, gst for status, lg for the Git graph,
  sail and zola. Run `help` for mkcd, path, croot, serve, extract and devcheck.

## Files and maintenance

~/.bashrc loads ~/.bashrc.d/*.sh. See 60-search.sh for search and aliases,
65-browse.sh for Git and Docker, and 90-prompt.sh for fzf, Starship and zoxide.
~/.inputrc controls vi mode. ~/.config/nvim/plugin/terminal_search.lua adds the two
fzf.vim mappings. ~/.gitconfig holds the pager settings.

The signed Fedora 43 RPMs for fd-find, git-delta, yq, zoxide and tealdeer were
extracted under ~/.local. DNF does not update these copies. Refresh them manually
or migrate to system RPMs after resolving the tldr command conflict.
Bash completions are under ~/.local/share/bash-completion/completions.

## Restore

The private backup is ~/.local/state/terminal-backup.LeCByHVr. It includes the original
Bash files, .gitconfig, nvim directory, base revision and an installed file list.
Check `git -C ~ status` and save later edits first. From the home repository run

```bash
git -C ~ revert 243989c 6de7bbf 53a7c4b bd392d3
```

This keeps the guide. To also disable the local installations, review the manifest
and move the listed files aside if they have not been replaced since setup.

```bash
backup="$HOME/.local/state/terminal-backup.LeCByHVr"
cat "$backup/installed"
while IFS= read -r file; do
    dest="$backup/disabled/${file#"$HOME"/}"
    mkdir -p "$(dirname "$dest")" && mv -in -- "$file" "$dest"
done < "$backup/installed"
```

Open a new terminal. The tealdeer cache and zoxide history can stay in place.
