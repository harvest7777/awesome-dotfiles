vim.opt.showtabline = 2
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.scrolloff = 14
vim.opt.signcolumn = 'yes'
vim.opt.cursorline = true
vim.opt.cmdheight = 0
vim.opt.foldlevel = 99
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.swapfile = false
vim.opt.undofile = true -- persistent undo across sessions
vim.opt.clipboard = 'unnamedplus'
vim.opt.iskeyword:append("-")

vim.o.updatetime = 250 -- CursorHold fires this soon; drives reference highlighting
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  callback = function()
    vim.cmd("checktime")
  end,
})

-- Briefly flash what was just yanked
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'text' },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Underline typos in prose; ]s / [s jump between them, z= suggests fixes
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'markdown', 'text', 'gitcommit' },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = 'en_us'
  end,
})

local cursor_positions = {}

vim.api.nvim_create_autocmd('BufLeave', {
  callback = function()
    cursor_positions[vim.api.nvim_get_current_buf()] = vim.api.nvim_win_get_cursor(0)
  end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    local pos = cursor_positions[buf]
    if pos then
      pcall(vim.api.nvim_win_set_cursor, 0, pos)
    else
      local mark = vim.api.nvim_buf_get_mark(0, '"')
      local line_count = vim.api.nvim_buf_line_count(0)
      if mark[1] > 0 and mark[1] <= line_count then
        vim.api.nvim_win_set_cursor(0, mark)
      end
    end
  end,
})

vim.diagnostic.config({
  virtual_text = {
    spacing = 2,
    prefix = '■',
    format = function(diag)
      return diag.message:sub(1, 60) .. (diag.message:len() > 60 and '...' or '')
    end,
  },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = 'rounded',
    source = true,
  },
})

-- Hard-wrap at 80 in every filetype, typing included. Set on FileType so it
-- lands after ftplugins, which reset textwidth and drop the 't' flag.
vim.o.textwidth = 80
vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    vim.opt_local.textwidth = 80
    vim.opt_local.formatoptions:append('t')
  end,
})
