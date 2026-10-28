-- Solve LeetCode problems inside nvim: `nvim leetcode.nvim` or :Leet.
-- Sign in once by pasting the LEETCODE_SESSION/csrftoken cookie when prompted.
local arg = 'leetcode.nvim'

return {
  'kawre/leetcode.nvim',
  -- load at startup only when launched as `nvim leetcode.nvim`
  lazy = vim.fn.argv(0, -1) ~= arg,
  cmd = 'Leet',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'MunifTanjim/nui.nvim',
    'nvim-telescope/telescope.nvim',
  },
  opts = {
    arg = arg,
    lang = 'python3',
    picker = { provider = 'telescope' },
    hooks = {
      -- keep problem buffers out of the cwd's persistence session
      enter = {
        function() pcall(function() require('persistence').stop() end) end,
      },
      question_enter = {
        function(q)
          -- the plugin folds imports with :N,Mfold, which treesitter's
          -- foldmethod=expr rejects, so switch this window to manual first
          vim.api.nvim_win_call(q.winid, function()
            vim.wo.foldmethod = 'manual'
            vim.cmd('normal! zE')
          end)
          q:editor_fold_imports(false)

          local map = function(lhs, cmd, desc)
            vim.keymap.set('n', lhs, '<cmd>Leet ' .. cmd .. '<cr>', { buffer = q.bufnr, desc = 'Leet: ' .. desc })
          end
          map('<leader>kr', 'run', 'run against test cases')
          map('<leader>ks', 'submit', 'submit')
          map('<leader>kc', 'console', 'toggle console')
          map('<leader>kd', 'desc', 'toggle description')
          map('<leader>kl', 'list', 'problem list')
          map('<leader>kt', 'tabs', 'open problems')
          map('<leader>ky', 'yank', 'yank solution')
          map('<leader>kR', 'reset', 'reset code to the starter template')
          map('<leader>ko', 'open', 'open in browser')
          map('<leader>km', 'menu', 'menu')
        end,
      },
    },
  },
}
