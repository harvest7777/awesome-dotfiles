---
name: restart-nvim
description: Restart all of the user's running Neovim instances in place so they load config changes (new plugins, keymaps, options). Use after editing their nvim config when they ask to reload/restart nvim, or ask to "find my nvim sessions". Skips any nvim with unsaved changes by default.
---

# Restart running nvims

Re-sourcing the config does not work with lazy.nvim, so new config is loaded by restarting. Neovim 0.12's `:restart` relaunches nvim in the same terminal with the same arguments; the user's persistence.nvim saves the session on quit and restores it on start, so open files come back.

## Steps

1. Dry run first and show the user what would happen:
   ```bash
   ~/.agents/skills/restart-nvim/restart-nvim.sh --dry-run
   ```
2. Restart. By default any nvim with unsaved changes is **skipped** (`:restart` would refuse it anyway); tell the user which ones were skipped and which unsaved files are holding them:
   ```bash
   ~/.agents/skills/restart-nvim/restart-nvim.sh
   ```
   Only pass `--include-unsaved` if the user explicitly asks to save and restart those too. It runs `:wa` in them first, which writes their files to disk.
3. The script waits, then lists the nvims running now. Compare against step 1: every restarted one should be back in the same folder with the same number of buffers. To confirm the new config loaded, check for something the change added, e.g. a new keymap:
   ```bash
   nvim --server <socket> --remote-expr '!empty(maparg(" mi","n"))'
   ```

## How it works

- Each nvim listens on `$TMPDIR/nvim.$USER/<random>/nvim.<pid>.0`. Sockets whose pid is gone are leftovers and are ignored.
- `nvim --server <sock> --remote-expr` reads state (cwd, unsaved buffers); `--remote-send '<C-\><C-n>:restart<CR>'` types into it.
- Calls are wrapped in `perl -e 'alarm 3; exec @ARGV'` because a stuck socket can hang and macOS has no `timeout`.
- Neogit tabs don't come back after a restart (the config closes Neogit on exit); `:Neogit` reopens it.
