vim.lsp.config('lua_ls', {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
      diagnostics = {
        globals = { 'vim' },
      },
    }
  }
})

vim.lsp.config('bashls', {
  cmd = { 'bash-language-server', 'start' },
  filetypes = { 'sh', 'bash' },
  root_markers = { '.git' },
})

vim.lsp.config('jsonnet_ls', {
  cmd = { vim.fn.expand('~/go/bin/jsonnet-language-server'), '-t' },
  filetypes = { 'jsonnet', 'libsonnet' },
  root_markers = { 'jsonnetfile.json', '.git' },
})

vim.lsp.config('pyright', {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'setup.py', 'requirements.txt', '.git' },
  settings = {
    python = {
      analysis = {
        typeCheckingMode = 'basic',
      }
    }
  }
})

-- TypeScript 7 (native) ships no tsserver, so typescript-language-server can't
-- start there; it has its own LSP via `tsc --lsp`. Pick per project.
local function uses_ts7(root)
  local ok, lines = pcall(vim.fn.readfile, root .. '/node_modules/typescript/package.json')
  return ok and table.concat(lines):match('"version":%s*"7') ~= nil
end

local ts_filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }
local ts_root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' }

vim.lsp.config('ts_ls', {
  cmd = { 'typescript-language-server', '--stdio' },
  filetypes = ts_filetypes,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, ts_root_markers)
    if root and not uses_ts7(root) then on_dir(root) end
  end,
})

vim.lsp.config('tsgo', {
  cmd = function(dispatchers, config)
    local tsc = config.root_dir .. '/node_modules/.bin/tsc'
    return vim.lsp.rpc.start({ tsc, '--lsp', '--stdio' }, dispatchers, { cwd = config.root_dir })
  end,
  filetypes = ts_filetypes,
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, ts_root_markers)
    if root and uses_ts7(root) then on_dir(root) end
  end,
})

vim.lsp.config('yamlls', {
  cmd = { 'yaml-language-server', '--stdio' },
  filetypes = { 'yaml', 'yml' },
  root_markers = { '.git' },
  settings = {
    yaml = {
      schemas = {
      }
    }
  }
})

vim.lsp.config('clangd', {
  -- lets clangd ask Homebrew GCC for its headers when a .clangd picks it as compiler
  cmd = { 'clangd', '--query-driver=/opt/homebrew/bin/g++-15' },
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
  root_markers = { 'compile_commands.json', 'compile_flags.txt', '.git' },
})

vim.lsp.config('gopls', {
  cmd = { vim.fn.expand('~/go/bin/gopls') },
  filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
  root_markers = { 'go.work', 'go.mod', '.git' },
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
    }
  }
})

vim.lsp.config('texlab', {
  cmd = { 'texlab' },
  filetypes = { 'tex', 'plaintex', 'bib' },
  root_markers = { '.latexmkrc', 'latexmkrc', '.git' },
  settings = {
    texlab = {
      -- vimtex owns compilation; texlab is here for completion and chktex
      build = { onSave = false },
      chktex = {
        onOpenAndSave = true,
        onEdit = false, -- linting every keystroke makes math typing flicker
      },
      formatterLineLength = 100,
    }
  }
})

vim.lsp.config('html', {
  cmd = { 'vscode-html-language-server', '--stdio' },
  filetypes = { 'html' },
  root_markers = { 'package.json', '.git' },
  init_options = { provideFormatter = false }, -- prettier formats html
})

-- highlight every usage of the symbol under the cursor
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client:supports_method('textDocument/documentHighlight') then return end
    local group = vim.api.nvim_create_augroup('lsp_document_highlight_' .. ev.buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      group = group, buffer = ev.buf, callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      group = group, buffer = ev.buf, callback = vim.lsp.buf.clear_references,
    })
  end,
})
