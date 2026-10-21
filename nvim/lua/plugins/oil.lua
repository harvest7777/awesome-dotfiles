-- File explorer that edits directories like buffers: rename, create, move and
-- delete by editing the listing, then :w to apply
return {
  'stevearc/oil.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  -- not lazy, so it can take over `nvim .` and :e <dir>
  lazy = false,
  opts = {
    default_file_explorer = true,
    keymaps = {
      -- same keys as yazi had
      ['<C-v>'] = { 'actions.select', opts = { vertical = true }, desc = 'Open in vertical split' },
      ['<C-x>'] = { 'actions.select', opts = { horizontal = true }, desc = 'Open in horizontal split' },
      ['<C-y>'] = { 'actions.yank_entry', opts = { modify = ':.' }, desc = 'Copy relative path' },
      ['<C-s>'] = {
        function()
          require('telescope.builtin').live_grep({ cwd = require('oil').get_current_dir() })
        end,
        desc = 'Grep in this directory',
      },
    },
  },
  config = function(_, opts)
    require('oil').setup(opts)

    -- Always show a preview of the entry under the cursor in a split on the
    -- right; it follows the cursor as you move
    vim.api.nvim_create_autocmd('User', {
      pattern = 'OilEnter',
      callback = vim.schedule_wrap(function(args)
        local oil = require('oil')
        if vim.api.nvim_get_current_buf() == args.data.buf and oil.get_cursor_entry() then
          oil.open_preview()
        end
      end),
    })

    -- Remember the directory oil was last left in, for <leader>ne
    vim.api.nvim_create_autocmd('BufLeave', {
      pattern = 'oil://*',
      callback = function()
        local dir = require('oil').get_current_dir()
        if dir then vim.g.oil_last_directory = dir end
      end,
    })
  end,
}
