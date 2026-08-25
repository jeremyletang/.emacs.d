# Emacs config

Emacs 29.4 (Homebrew, `/opt/homebrew/Cellar/emacs`). Primary languages: Rust, Go,
Zig, Solidity/Move, TypeScript, C++.

## Fresh-machine bootstrap

```sh
git clone <this repo> ~/.emacs.d
emacs --batch --eval '(progn (require (quote package)) (package-refresh-contents) (package-install-selected-packages t))'
```

Packages are declared in `package-selected-packages` (see `custom.el`). `elpa/` is
gitignored — never commit it.

Then install the tree-sitter grammars (compiled, so also gitignored):

```
M-x my/treesit-install-all
```

Note: Emacs 29.4 supports tree-sitter **ABI 13-14 only**. If a grammar fails to
load with `version-mismatch 15`, pin it to an older tag in
`treesit-language-source-alist` — `javascript` is already pinned to `v0.21.4`
for this reason.

## Required language servers

`init.el` starts LSP for these modes. A missing server means lsp-mode prompts on
every buffer of that type.

| Language   | Server                       | Install                                     |
|------------|------------------------------|---------------------------------------------|
| Go         | `gopls`                      | `go install golang.org/x/tools/gopls@latest` |
| Rust       | `rust-analyzer`              | `rustup component add rust-analyzer`        |
| Zig        | `zls`                        | https://github.com/zigtools/zls             |
| C/C++      | `clangd`                     | Xcode CLT (ships at `/usr/bin/clangd`)      |
| TypeScript | `typescript-language-server` | `npm i -g typescript-language-server`       |
| Solidity   | `solidity-ls`                | `npm i -g @nomicfoundation/solidity-language-server` |
| Python     | `basedpyright`               | `uv tool install basedpyright`              |

### Known gaps

- `solidity-ls` and `typescript-language-server` currently resolve under
  **nvm node v16.15.0**, which is EOL. Reinstall them on a supported node.
- No Python server installed; the `python-mode` LSP hook is commented out in
  `init.el` until one is. Uncomment it after installing `basedpyright`.
- `terraform-ls`, `elixir-ls`, and `yaml-language-server` are not installed —
  those modes are edit-only (no LSP hook registered for them).

## Layout

- `early-init.el` — GC / frame / subprocess tuning, runs before package init
- `init.el` — main config
- `custom.el` — Customize's writes, incl. `package-selected-packages`

## Housekeeping

`backups/` and `auto-save-list/` are gitignored and grow without bound.
`delete-old-versions` caps versions *per file*, not overall. Prune occasionally:

```sh
find ~/.emacs.d/backups -type f -mtime +180 -delete
```
