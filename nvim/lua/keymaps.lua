-------------------------------------------------------------------------------
-- PR links
-------------------------------------------------------------------------------
local function read_cache(cache_path)
  local f = io.open(cache_path, "r")
  if not f then
    return {}
  end
  local content = f:read("*a")
  f:close()
  if content == "" then
    return {}
  end
  local ok, data = pcall(vim.json.decode, content)
  if not ok or type(data) ~= "table" then
    return {}
  end
  return data
end

local function get_pr_link_key()
  local repository_root = vim.trim(vim.fn.system("git rev-parse --show-toplevel"))
  local branch_name = vim.trim(vim.fn.system("git rev-parse --abbrev-ref HEAD"))
  return repository_root .. "-" .. branch_name
end

vim.keymap.set('n', '<leader>ip', function()
  local opts = { prompt = 'Enter pr link', scope = 'buffer' }

  vim.ui.input(opts, function(input)
    local valid = input ~= '' and input ~= nil
    if valid then
      local state_path = vim.fs.joinpath(vim.fn.stdpath("state"), "pr_links.json")

      local data = read_cache(state_path)

      local pr_link_key = get_pr_link_key()

      data[pr_link_key] = input

      local f = io.open(state_path, "w")
      if not f then
        return
      end
      f:write(vim.json.encode(data))
      f:close()
      vim.notify('Saved ' .. input)
    end
  end)
end, { desc = 'Save PR link for this branch' })

vim.keymap.set('n', '<leader>gp', function()
  local pr_link_key = get_pr_link_key()
  local state_path = vim.fs.joinpath(vim.fn.stdpath("state"), "pr_links.json")
  local data = read_cache(state_path)
  local pr_link = data[pr_link_key]
  if not pr_link then
    local legacy_key = vim.fn.getcwd() .. "-" .. vim.fn.system("git rev-parse --abbrev-ref HEAD")
    pr_link = data[legacy_key]
  end
  if not pr_link then
    vim.notify('No saved link for this branch', vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", pr_link)
  vim.notify('Copied ' .. pr_link)
end, { desc = "Copy this branch's PR link" })

-------------------------------------------------------------------------------
-- File actions
-------------------------------------------------------------------------------
vim.keymap.set('n', '<leader>bx', function()
  local bufnr = vim.api.nvim_get_current_buf()

  if vim.bo[bufnr].modified then
    vim.notify('Buffer has unsaved changes', vim.log.levels.ERROR)
    return
  end

  vim.cmd('bp')
  vim.api.nvim_buf_delete(bufnr, {})
end, { desc = 'Close buffer (if saved)' })
vim.keymap.set('n', '<leader>ww', '<cmd>w<cr>', { desc = 'Write file' })
vim.keymap.set('n', '<leader>wa', '<cmd>wa<cr>', { desc = 'Write all' })
vim.keymap.set('n', '<leader>qq', function()
  -- Refuse to quit while any file has unsaved changes. grug-far's buffer
  -- always counts as modified, so it's ignored and killed separately.
  local unsaved = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and vim.bo[buf].modified and vim.bo[buf].filetype ~= 'grug-far' then
      table.insert(unsaved, vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':t'))
    end
  end
  if #unsaved > 0 then
    vim.notify('Unsaved changes: ' .. table.concat(unsaved, ', '), vim.log.levels.WARN)
    return
  end

  if package.loaded['grug-far'] then
    pcall(require('grug-far').kill_instance, 'main')
  end
  vim.cmd('qa!')
end, { desc = 'Quit (if all saved)' })
vim.keymap.set('n', '<leader>cc', function()
  vim.cmd('write')
  local src = vim.fn.expand('%:t')
  local out = vim.fn.expand('%:t:r')
  vim.system({ 'clang++', '-std=c++17', '-stdlib=libc++', src, '-o', out },
    { cwd = vim.fn.expand('%:p:h'), text = true },
    function(res)
      vim.schedule(function()
        if res.code == 0 then
          vim.notify('Compiled ' .. out)
        else
          vim.notify(res.stderr, vim.log.levels.ERROR)
        end
      end)
    end)
end, { desc = 'Compile current C++ file' })

-------------------------------------------------------------------------------
-- Neogit
-------------------------------------------------------------------------------
local function real_path_for_current_buffer()
  local name = vim.api.nvim_buf_get_name(0)
  local rel = name:match("^neogit://[^/]+/(.+)$")
  if not rel then
    return nil
  end
  local root = vim.trim(vim.fn.system("git rev-parse --show-toplevel"))
  if vim.v.shell_error ~= 0 or root == "" then
    return nil
  end
  return root .. "/" .. rel
end

vim.keymap.set('n', '<leader>p', function()
  vim.fn.setreg("+", real_path_for_current_buffer() or vim.fn.expand("%:p"))
end, { desc = 'Copy absolute path' })

vim.keymap.set('n', '<leader>P', function()
  local abs = real_path_for_current_buffer()
  local rel = abs and vim.fn.fnamemodify(abs, ":~:.") or vim.fn.fnamemodify(vim.fn.expand("%"), ":~:.")
  vim.fn.setreg("+", rel)
end, { desc = 'Copy relative path' })

vim.keymap.set('n', '<leader>nf', function()
  local real = real_path_for_current_buffer()
  if not real then
    vim.notify('Not in a Neogit commit-preview buffer', vim.log.levels.WARN)
    return
  end
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.cmd('edit ' .. vim.fn.fnameescape(real))
  local line = math.min(cursor[1], vim.api.nvim_buf_line_count(0))
  local line_text = vim.api.nvim_buf_get_lines(0, line - 1, line, false)[1] or ""
  local col = math.min(cursor[2], #line_text)
  pcall(vim.api.nvim_win_set_cursor, 0, { line, col })
end, { desc = 'Open real file from Neogit preview' })

-------------------------------------------------------------------------------
-- Editor toggles
-------------------------------------------------------------------------------
vim.keymap.set('n', '<leader>lb', function()
  vim.wo.wrap = not vim.wo.wrap
  vim.wo.linebreak = vim.wo.wrap
end, { desc = 'Toggle line wrap' })

-------------------------------------------------------------------------------
-- LSP
-------------------------------------------------------------------------------
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic under cursor' })
vim.keymap.set('i', '<C-Space>', function() vim.lsp.buf.signature_help({ border = 'rounded', max_width = 80 }) end,
  { desc = 'Signature help' })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local map = function(keys, fn, desc)
      vim.keymap.set('n', keys, fn, { buffer = ev.buf, desc = desc })
    end
    map('gd', vim.lsp.buf.definition, 'Go to definition')
    map('gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('gr', vim.lsp.buf.references, 'Go to references')
    map('gi', vim.lsp.buf.implementation, 'Go to implementation')
    map('K', function() vim.lsp.buf.hover({ border = 'rounded', max_width = 80 }) end, 'Hover docs')
    map('<leader>rn', vim.lsp.buf.rename, 'Rename symbol')
    map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
  end,
})

-------------------------------------------------------------------------------
-- Clipboard and buffer navigation
-------------------------------------------------------------------------------
vim.keymap.set("x", "<leader>p", [["_dP]], { desc = 'Paste without overwriting clipboard' })

-------------------------------------------------------------------------------
-- Scrolling and tabs
-------------------------------------------------------------------------------
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center' })
vim.keymap.set('n', 'n', 'nzz', { desc = 'Next match and center' })
vim.keymap.set('n', 'N', 'Nzz', { desc = 'Prev match and center' })

vim.keymap.set('n', '<leader>gx', '<cmd>tabclose<cr>', { desc = 'Close tab' })

-------------------------------------------------------------------------------
-- Noice
-------------------------------------------------------------------------------
vim.keymap.set('n', '<leader>nd', '<cmd>Noice dismiss<cr>', { desc = 'Dismiss notifications' })
vim.keymap.set('n', '<leader>na', '<cmd>Noice all<cr>', { desc = 'Message history' })
vim.keymap.set('n', '<leader>nl', '<cmd>Noice last<cr>', { desc = 'Last message' })

-------------------------------------------------------------------------------
-- Window management
-------------------------------------------------------------------------------
vim.keymap.set('n', '<leader>w|', vim.cmd.vsplit, { desc = 'Split right' })
vim.keymap.set('n', '<leader>w-', vim.cmd.split, { desc = 'Split below' })
vim.keymap.set('n', '<leader>wd', vim.cmd.close, { desc = 'Close window' })

vim.keymap.set('n', '<leader>wn', '<C-w>w', { desc = 'Next window' })
vim.keymap.set('n', '<leader>wh', '<C-w>h', { desc = 'Window left' })
vim.keymap.set('n', '<leader>wj', '<C-w>j', { desc = 'Window below' })
vim.keymap.set('n', '<leader>wk', '<C-w>k', { desc = 'Window above' })
vim.keymap.set('n', '<leader>wl', '<C-w>l', { desc = 'Window right' })

vim.keymap.set('n', '<C-Up>', '<cmd>resize +5<cr>', { desc = 'Taller window' })
vim.keymap.set('n', '<C-Down>', '<cmd>resize -5<cr>', { desc = 'Shorter window' })
vim.keymap.set('n', '<C-Left>', '<cmd>vertical resize -5<cr>', { desc = 'Narrower window' })
vim.keymap.set('n', '<C-Right>', '<cmd>vertical resize +5<cr>', { desc = 'Wider window' })

-- Zoom like tmux's prefix z: grow this window to fill the tab, then put every
-- window back at its old size. The saved sizes live on the tab (t:zoom_restore).
vim.keymap.set('n', '<leader>wz', function()
  if vim.t.zoom_restore then
    vim.cmd(vim.t.zoom_restore)
    vim.t.zoom_restore = nil
  else
    vim.t.zoom_restore = vim.fn.winrestcmd()
    vim.cmd('wincmd | | wincmd _')
  end
end, { desc = 'Toggle zoom window' })

-- winrestcmd() resizes by window number, so a split opened or closed while
-- zoomed would restore the wrong windows; drop the zoom and even them out.
-- Floats (hover, completion, noice) come and go constantly, so skip those.
vim.api.nvim_create_autocmd({ 'WinNew', 'WinClosed' }, {
  callback = function(ev)
    if not vim.t.zoom_restore then return end
    local win = ev.event == 'WinClosed' and tonumber(ev.match) or vim.api.nvim_get_current_win()
    if vim.api.nvim_win_get_config(win).relative ~= '' then return end
    vim.t.zoom_restore = nil
    vim.schedule(function() vim.cmd('wincmd =') end)
  end,
})

-------------------------------------------------------------------------------
-- Telescope
-------------------------------------------------------------------------------
-- Pickers made through remember_query open with the last query typed in.
-- Enter reruns it, and the first character typed replaces it instead of
-- appending to it. Each picker remembers its own query.
local function remember_query()
  local last_query = ''
  return function(opts)
    opts.default_text = last_query
    opts.attach_mappings = function(prompt_bufnr)
      local picker = require('telescope.actions.state').get_current_picker(prompt_bufnr)
      local prefilled = last_query

      vim.api.nvim_create_autocmd('BufLeave', {
        buffer = prompt_bufnr,
        once = true,
        callback = function() last_query = picker:_get_prompt() end,
      })

      -- Runs after telescope has typed in the default text, so the first
      -- change seen here is the user's
      if prefilled ~= '' then
        vim.api.nvim_buf_attach(prompt_bufnr, false, {
          on_lines = function()
            local prompt = picker:_get_prompt()
            -- Characters added at the end replace the query; anything else
            -- (backspace, editing in the middle) edits it as usual
            if #prompt > #prefilled and prompt:sub(1, #prefilled) == prefilled then
              vim.schedule(function() picker:reset_prompt(prompt:sub(#prefilled + 1)) end)
            end
            return true -- detach: only the first change is special
          end,
        })
      end
      return true
    end
    return opts
  end
end

local with_last_find_query = remember_query()

vim.keymap.set('n', '<leader>fn', function()
  local dir = vim.fn.getcwd()
  require('telescope.builtin').find_files(with_last_find_query({
    prompt_title = 'Find files in ' .. vim.fn.fnamemodify(dir, ':~'),
    cwd = dir,
    hidden = true,
    -- hidden = true would otherwise drag in every object under .git/
    file_ignore_patterns = { '^%.git/', '/%.git/' },
  }))
end, { desc = 'Find file' })

local with_last_buffer_query = remember_query()

vim.keymap.set('n', '<leader>bn', function()
  require('telescope.builtin').buffers(with_last_buffer_query({
    prompt_title = 'Open buffers',
    sort_mru = true,
  }))
end, { desc = 'Find open buffer' })

vim.keymap.set('n', '<leader>dn', function()
  local root = vim.fn.getcwd()
  require('telescope.builtin').find_files({
    prompt_title = 'Find directories (from ' .. vim.fn.fnamemodify(root, ':~') .. ')',
    find_command = { 'fd', '--type', 'd', '--base-directory', root },
    cwd = root,
  })
end, { desc = 'Find directory' })

-------------------------------------------------------------------------------
-- Oil
-------------------------------------------------------------------------------
-- With no argument oil opens the current file's folder, cursor on the file
vim.keymap.set('n', '<leader>no', function() require('oil').open() end,
  { desc = "Explore current file's folder" })
vim.keymap.set('n', '-', function() require('oil').open() end, { desc = 'Explore parent folder' })

vim.keymap.set('n', '<leader>oo', function()
  vim.fn.jobstart({ 'open', vim.fn.expand('%:p:h') }, { detach = true })
end, { desc = "Open file's folder in Finder" })

local function explorer_root()
  local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
  return (vim.v.shell_error == 0 and root) or vim.fn.getcwd()
end

vim.keymap.set('n', '<leader>nr', function()
  require('oil').open(explorer_root())
end, { desc = 'Explore git root' })

vim.keymap.set('n', '<leader>ne', function()
  local dir = vim.g.oil_last_directory
  if not dir or vim.fn.isdirectory(dir) == 0 then
    dir = explorer_root()
  end
  require('oil').open(dir)
end, { desc = 'Explore where last left' })

-------------------------------------------------------------------------------
-- Todo
-------------------------------------------------------------------------------
local function toggle_todo_line(line)
  if line:match('%[x%]') then
    return (line:gsub('%[x%]', '[ ]', 1))
  elseif line:match('%[ %]') then
    return (line:gsub('%[ %]', '[x]', 1))
  end
  return line
end

local function add_todo_line(line)
  if line:match('^%s*%-%s*%[[ xX]%]') then
    return line -- already a checkbox, leave it alone
  end
  if line:match('^%s*$') then
    return '- [ ] '
  end
  return '- [ ] ' .. line
end

-- '< and '> only get updated to the just-made selection's bounds once you
-- actually *leave* Visual mode -- and a Lua function bound straight to a
-- visual-mode keymap runs while still IN Visual mode (mode() == 'v'/'V'),
-- before that update happens, so line("'<")/line("'>") read stale/zeroed
-- marks. The classic fix: map to a literal `:` command instead of a Lua
-- function. Pressing `:` from Visual mode is itself what makes Vim leave
-- Visual mode and set the marks -- <C-u> then clears the `'<,'>` range
-- Vim auto-inserts on the command line, since we read the marks ourselves.
local function apply_to_visual_selection(transform)
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  for lnum = start_line, end_line do
    vim.fn.setline(lnum, transform(vim.fn.getline(lnum)))
  end
end

vim.keymap.set('n', '<leader>x', function()
  vim.api.nvim_set_current_line(toggle_todo_line(vim.api.nvim_get_current_line()))
end, { desc = 'Toggle todo checkbox' })

_G.__todo_toggle_range = function() apply_to_visual_selection(toggle_todo_line) end
vim.keymap.set('v', '<leader>x', ':<C-u>lua __todo_toggle_range()<CR>',
  { silent = true, desc = 'Toggle todo checkboxes' })

vim.keymap.set('n', '<leader>td', function()
  vim.api.nvim_set_current_line(add_todo_line(vim.api.nvim_get_current_line()))
end, { desc = 'Turn line into todo' })

_G.__todo_add_range = function() apply_to_visual_selection(add_todo_line) end
vim.keymap.set('v', '<leader>td', ':<C-u>lua __todo_add_range()<CR>',
  { silent = true, desc = 'Turn lines into todos' })

-------------------------------------------------------------------------------
-- Folding
-------------------------------------------------------------------------------
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method('textDocument/foldingRange') then
      local win = vim.api.nvim_get_current_win()
      vim.wo[win][0].foldexpr = 'v:lua.vim.lsp.foldexpr()'
    end
  end,
})
