# wok

Neovim without the config.

Install it, open a project, and use it. Plugins, language servers, defaults, and upgrades are maintained together and shipped as releases.

```sh
brew install drewradcliff/tap/wok
wok .
```

![wok with the file explorer open and a JavaScript hover showing a function's documentation](docs/screenshot.png)

## What's different

- **Upgrades like an app.** `brew upgrade wok` when there's a new release.
- **Neovim-first.** Uses Neovim 0.12's plugin manager, completion, and LSP support, with a deliberately small plugin set.
- **Languages just work.** Open a supported project and wok installs the appropriate language server without requiring Mason.
- **Native feeling.** Configured out of the box. Focused on macOS for now.
- **Code review built in.** Review working-tree changes without leaving the editor.

| Key | Action |
| --- | --- |
| `Space Space` / `Cmd-P` | Find files |
| `Space /` | Search in project |
| `Space e` | Toggle file explorer |
| `Space g d` | Review changes |
| `gd` | Definition |
| `K` | Documentation |
| `Space s d` | Diagnostics |

See [all keys](docs/keys.md)

## Languages

The first time you open a supported file, syntax highlighting and managed language servers download in the background.

| Language | Support |
| --- | --- |
| TypeScript / JavaScript | Built in |
| Python | Built in |
| Rust | Built in; requires Rust |
| Go | Built in; requires Go |
| Swift, C, C++ | Uses Xcode tools |
| [Blood](https://blood-lang.org/) | Built-in highlighting; LSP requires Blood |

Blood is experimental. Syntax highlighting and folding download on first open of a `.blood` file, like other languages. Install the [official Blood toolchain](https://github.com/anomalyco/blood#get-started) for diagnostics, hover, definitions, and symbols in projects with a `workspace.blood` or `package.blood` manifest; wok uses `blood lsp` from your PATH or `~/.blood/bin/blood`. The current server does not provide completion, rename, references, or formatting.

## Your settings

```lua
-- `~/.config/wok.lua`

vim.opt.relativenumber = true
vim.keymap.set("n", "<leader>q", "<Cmd>quit<CR>", { desc = "Quit" })
```
> wok works without any configuration. If you want to change a few things, such as an option or a keymap, put them here. It runs after wok's own config, and upgrades never touch it.

## Who it's for

- You use VS Code, Cursor, or Zed and want something smaller.
- You know Vim's keys, or want to learn them, and want an editor that's ready on day one rather than a project.
- You've maintained a Neovim config before and would rather not again.

It's probably not for you if:

- You want to build your setup piece by piece.
- You want a large plugin collection or an integrated debugger.

## Uninstall

```sh
brew uninstall wok
```

