-- open every Tab-marked entry, or just the current one when nothing is marked
local function open_selected(bufnr)
  local actions = require('telescope.actions')
  local picker = require('telescope.actions.state').get_current_picker(bufnr)
  local selections = picker:get_multi_selection()
  if #selections == 0 or not (selections[1].path or selections[1].filename) then
    return actions.select_default(bufnr)
  end

  actions.close(bufnr)
  for _, entry in ipairs(selections) do
    vim.cmd.edit(vim.fn.fnameescape(entry.path or entry.filename))
    if entry.lnum then
      pcall(vim.api.nvim_win_set_cursor, 0, { entry.lnum, math.max((entry.col or 1) - 1, 0) })
    end
  end
end

return {
  'nvim-telescope/telescope.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
  },
  config = function(_, opts)
    local telescope = require('telescope')
    telescope.setup(opts)
    telescope.load_extension('fzf')
  end,
  opts = {
    defaults = {
      preview = {
        treesitter = false,
      },
      mappings = {
        i = { ['<CR>'] = open_selected },
        n = { ['<CR>'] = open_selected },
      },
      get_selection_window = function(picker)
        local orig_win = picker.original_win_id
        if orig_win and vim.api.nvim_win_is_valid(orig_win) then
          local buf = vim.api.nvim_win_get_buf(orig_win)
          local ft = vim.api.nvim_get_option_value('filetype', { buf = buf })
          local is_float = vim.api.nvim_win_get_config(orig_win).relative ~= ''
          if not is_float and ft ~= 'neo-tree' then
            return orig_win
          end
        end

        for _, win in ipairs(vim.api.nvim_list_wins()) do
          local buf = vim.api.nvim_win_get_buf(win)
          local ft = vim.api.nvim_get_option_value('filetype', { buf = buf })
          local is_float = vim.api.nvim_win_get_config(win).relative ~= ''
          if not is_float and ft ~= 'neo-tree' then
            return win
          end
        end
        return 0
      end,
    },
  },
}
