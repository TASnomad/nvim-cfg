# nvim-cfg

Personal Neovim configuration, managed with [lazy.nvim](https://github.com/folke/lazy.nvim) and laid out for an AZERTY keyboard.

## Requirements

- Neovim 0.12 or later (used daily on 0.13)
- `git`
- [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`): file search and grep
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) and a C compiler: treesitter parsers
- A [Nerd Font](https://www.nerdfonts.com/): icons
- `node` on `PATH`: needed by the Node-based language servers (bash, TypeScript, JSON, Docker, GraphQL, Vim)

Optional:

- An AI CLI (`codex`, `claude`, `opencode`…) for [sidekick.nvim](https://github.com/folke/sidekick.nvim)
- `ENABLED_WAKATIME` set in the environment to enable WakaTime

## Install

```sh
git clone git@github.com:TASnomad/nvim-cfg.git ~/.config/nvim
nvim
```

The first start installs the plugins (versions pinned in `lazy-lock.json`). Language servers are installed by Mason, and treesitter parsers by nvim-treesitter.

## Layout

| Path | Content |
|---|---|
| `init.lua` | Entry point: loads the modules below, Neovide settings |
| `lua/lazy_setup.lua` | lazy.nvim bootstrap and options |
| `lua/plugins/*.lua` | Plugin specs, by area (`ui`, `editor`, `git`, `lsp`, `completion`, `ai`) |
| `lua/config/*.lua` | Configuration of the larger plugins (LSP, DAP, picker, statusline…) |
| `lua/options.lua` | Editor options |
| `lua/globals.lua` | Global variables (leader key, providers) |
| `lua/mappings.lua` | Global key mappings |
| `lua/autocommands.lua` | Autocommands (format on save, big files, highlights…) |
| `lua/usercommands.lua`, `lua/abbrevs.lua` | User commands and abbreviations |
| `after/ftplugin/` | Per-filetype settings |

## Key mappings

Leader is `<Space>`. Press it and wait to see the available mappings (which-key).

### AZERTY brackets

`(` and `)` act as `[` and `]`, so every bracket motion is typed without AltGr / Option:

| Keys | Action |
|---|---|
| `)d` / `(d` | Next / previous diagnostic (with its float) |
| `)c` / `(c` | Next / previous git hunk |
| `)q` / `(q` | Next / previous quickfix item |
| `)<Space>` / `(<Space>` | Insert an empty line below / above |

### Files and search

| Keys | Action |
|---|---|
| `<leader>ff` | Files |
| `<leader>fg` | Grep |
| `<leader>fb` | Buffers |
| `<leader>fr` | Recent files |
| `<leader>fh` | Help |
| `<leader>ft` | Tags |
| `<leader>fT` | TODO / FIX / HACK… comments |
| `<leader>op` | File tree |

### LSP

| Keys | Action |
|---|---|
| `gd` / `gD` | Definition / declaration |
| `grr` | References |
| `gri` | Implementation |
| `grt` | Type definition |
| `grx` | Run code lens |
| `grn` | Rename |
| `gra` | Code actions |
| `gO` | Document symbols |
| `K` / `gK` | Hover / signature help |
| `grf` | Format (buffer, or selection in visual mode) |
| `<leader>q` / `<leader>Q` | Diagnostics in the quickfix list / buffer diagnostics in the location list |
| `<leader>L` | Toggle inlay hints |

Files are formatted on save by the attached language servers.

### Git

| Keys | Action |
|---|---|
| `<leader>gg` | Neogit |
| `<leader>gb` | Blame (whole file) |
| `<leader>hp` / `<leader>hb` | Preview hunk / blame line |
| `<leader>hw` | Toggle word diff |

### Other

| Keys | Action |
|---|---|
| `<C-g>` | Toggle the floating terminal (double `<Esc>` for normal mode) |
| `<leader>u` | Undo tree |
| `<leader>aa` / `<leader>as` | AI assistant: toggle / select CLI |
| `<leader>d…` | Debugger (`<leader>du` UI, `<leader>dt` breakpoint, `<leader>dc` continue…) |
| `<A-j>` / `<A-k>` | Move line or selection down / up |
| `<leader>bk` | Delete buffer |
| `<leader>sv` | Restart Neovim (reload the config) |
