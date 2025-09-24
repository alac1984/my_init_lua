------------------------------------------------------------
-- 1. Plugins via vim-plug --------------------------------
------------------------------------------------------------
local Plug = vim.fn["plug#"]
vim.call("plug#begin")

Plug('gmarik/Vundle.vim')
Plug('rose-pine/neovim', { ['as'] = 'rose-pine' })
Plug('vim-scripts/indentpython.vim')
Plug('Valloric/YouCompleteMe')
Plug('dense-analysis/ale')
Plug('psf/black')
Plug('kien/ctrlp.vim')
Plug('tpope/vim-fugitive')
Plug('vim-airline/vim-airline')
Plug('vim-airline/vim-airline-themes')
Plug('Dimercel/todo-vim')
Plug('DavidEGx/ctrlp-smarttabs')
Plug('tpope/vim-commentary')
Plug('yuki-uthman/nvim-vimpad')
Plug('farfanoide/vim-kivy')
Plug('lepture/vim-jinja')
Plug('catppuccin/nvim', { ['as'] = 'catppuccin' })
Plug('lervag/vimtex')
Plug('alvan/vim-closetag')
Plug('AndrewRadev/tagalong.vim')
Plug('dccsillag/magma-nvim', { ['do'] = ':UpdateRemotePlugins' })
Plug('nvim-tree/nvim-tree.lua')
Plug('nvim-tree/nvim-web-devicons')
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope.nvim'
Plug 'famiu/bufdelete.nvim'
Plug 'stephpy/vim-yaml'

vim.call("plug#end")

------------------------------------------------------------
-- 2. Desabilita netrw (para nvim-tree) -------------------
------------------------------------------------------------
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

------------------------------------------------------------
-- 3. nvim-tree ------------------------------------------
------------------------------------------------------------
local function on_attach(bufnr)
  local api = require('nvim-tree.api')

  -- 1) Restaura TODOS os mapeamentos padrão do nvim-tree
  api.config.mappings.default_on_attach(bufnr)

  -- 2) Mantém SUA customização de Shift+I (toggle “tudo ou nada”)
  vim.keymap.set('n', 'I', function()
    api.tree.toggle_hidden_filter()     -- dotfiles/custom
    api.tree.toggle_gitignore_filter()  -- gitignored
  end, { buffer = bufnr, noremap = true, silent = true, nowait = true })
end

require('nvim-tree').setup {
  on_attach = on_attach,

  view = { width = 35, side = 'left' },
  renderer = { group_empty = true },
  update_focused_file = { enable = true, update_root = true },

  -- Esconde por padrão:
  filters = {
    dotfiles = true,
    custom   = {},
    git_clean = false,
  },
  git = {
    enable = true,
    ignore = true,  -- oculta itens do .gitignore inicialmente
  },
}
------------------------------------------------------------
-- 4. Opções globais -------------------------------------
------------------------------------------------------------
local opt = vim.opt
opt.termguicolors   = true
opt.encoding        = 'utf-8'
opt.clipboard:append('unnamedplus')
opt.wrap            = false
opt.number          = true
opt.foldmethod      = 'indent'
opt.foldlevel       = 99
opt.textwidth       = 0
opt.tw              = 0
opt.wildignore:append{
  '*.pyc','*.o','*.obj','*.svn','*.swp','*.class','*.hg',
  '*.DS_Store','*.min.*','__pycache__'
}

------------------------------------------------------------
-- 5. Leader & mapeamentos -------------------------------
------------------------------------------------------------
vim.g.mapleader = '\\'
local map = vim.keymap.set
map('n', '<Space>', '<Nop>', { silent = true })
map('n', '<C-f>', ':NvimTreeToggle<CR>', { silent = true })
map({'n','v'}, '++', '<Plug>NERDCommenterToggle')
map('n', '<F5>', ':TODOToggle<CR>')
map('n', 'K', '<Esc>')

------------------------------------------------------------
-- 6. Highlights & transparência -------------------------
------------------------------------------------------------
vim.cmd [[
  hi Normal   guibg=NONE ctermbg=NONE
  hi NormalNC guibg=#1f1d2e ctermbg=236
  highlight BadWhitespace ctermbg=red guibg=darkred
]]

------------------------------------------------------------
-- 7. Rose-Pine ------------------------------------------
------------------------------------------------------------
require('rose-pine').setup {
  variant = 'auto',
  dark_variant = 'main',
  disable_background = true,
  disable_float_background = true,
}
vim.cmd 'colorscheme rose-pine'

------------------------------------------------------------
-- 8. YouCompleteMe --------------------------------------
------------------------------------------------------------
vim.g.ycm_autoclose_preview_window_after_completion = 1
vim.g.ycm_semantic_triggers = { python = { 're!\\w{2}' } }
vim.g.ycm_auto_hover = ''
vim.opt.completeopt:remove('preview')

------------------------------------------------------------
-- 9. ALE -------------------------------------------------
------------------------------------------------------------
vim.g.ale_sign_column_always       = 1
vim.g.ale_linters                  = { python = {'flake8','mypy'} }
vim.g.ale_fixers                   = { python = {'black'} }
vim.g.ale_python_black_auto_poetry = 1
vim.g.ale_python_mypy_auto_poetry  = 1
vim.g.ale_python_mypy_options      = '--show-error-codes'
vim.g.ale_python_black_options     = '--line-length 88 --experimental-string-processing'
vim.g.ale_fix_on_save              = 1
vim.g.ale_virtualtext_cursor       = 'disabled'

------------------------------------------------------------
-- 10. Telescope “buffers” (com delete integrado) --------
------------------------------------------------------------
-- Substitui o SmartTabs
-- Requer os plugins:
--   Plug 'nvim-lua/plenary.nvim'
--   Plug 'nvim-telescope/telescope.nvim'
-- (adiciona esses dois no bloco de plugins lá em cima)
--
require('telescope').setup {
  defaults = {
    sorting_strategy = 'ascending',
    layout_config    = { prompt_position = 'top' },
    preview = { treesitter = false },
  },
  pickers = {
    buffers = {
      sort_lastused = true,
      theme         = 'dropdown',
      previewer     = false,
      mappings      = {
        i = { ['<C-d>'] = require('telescope.actions').delete_buffer },
        n = { ['dd']    = require('telescope.actions').delete_buffer },
      },
    },
  },
}

-- Atalho: <leader>p abre a lista de buffers
map('n', '<leader>p', '<cmd>Telescope buffers<CR>', { silent = true })

------------------------------------------------------------
-- 11. Vimpad --------------------------------------------
------------------------------------------------------------
map('n', '<leader>t', '<Plug>(vimpad-toggle)')
vim.g.vimpad_prefix = '✓'
vim.g.vimpad_suffix = ''
vim.cmd [[
  highlight VimpadOutput      ctermfg=LightCyan    ctermbg=DarkBlue
  highlight VimpadOutputError ctermfg=LightMagenta ctermbg=DarkMagenta
  highlight VimpadOutput      guifg=LightCyan    guibg=DarkBlue
  highlight VimpadOutputError guifg=LightMagenta guibg=DarkMagenta
]]

------------------------------------------------------------
-- 12. Terminal Toggle -------------------------------------
------------------------------------------------------------
local term = { buf = 0, win = 0 }

function _G.TermToggle(height)
  -- Se a janela do terminal existe, só esconder
  if term.win ~= 0 and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win)
    term.win = 0
    return
  end

  -- Abre nova janela na base
  vim.cmd('botright new')
  vim.cmd('resize ' .. (height or 12))

  if term.buf ~= 0 and vim.api.nvim_buf_is_valid(term.buf) then
    -- Reusa o buffer de terminal existente (NÃO chama termopen de novo)
    vim.api.nvim_set_current_buf(term.buf)
  else
    -- Cria um terminal novo no buffer vazio recém-aberto
    term.buf = vim.api.nvim_get_current_buf()
    vim.fn.termopen(vim.o.shell, { detach = 0 })   -- <<< uma única vez
    -- Não listar no :ls nem no Telescope buffers
    vim.bo[term.buf].buflisted = false
    -- Cosmética
    vim.cmd([[setlocal nonumber norelativenumber signcolumn=no]])
  end

  term.win = vim.api.nvim_get_current_win()
  vim.cmd('startinsert')
end

-- Atalhos
map('n', '<A-t>', '<cmd>lua TermToggle(12)<CR>', { silent = true })
map('i', '<A-t>', '<Esc><cmd>lua TermToggle(12)<CR>', { silent = true })
map('t', '<A-t>', [[<C-\><C-n><cmd>lua TermToggle(12)<CR>]], { silent = true })
map('t', '<Esc>', [[<C-\><C-n>]], { silent = true })
map('t', ':q!', [[<C-\><C-n>:q!<CR>]], { silent = true })


-- Função para eliminar os buffers No Name que o terminal cria
--
vim.api.nvim_create_user_command('BWipeUnnamed', function()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.fn.bufname(b) == '' and vim.api.nvim_buf_is_loaded(b) then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  end
end, {})

-- Comando :Q / :Q! que fecha buffer preservando o layout (usa Bdelete se houver)
vim.api.nvim_create_user_command('Q', function(opts)
  local bang = opts.bang and '!' or ''
  local is_normal_buf = (vim.bo.buftype == '') and (vim.fn.buflisted(0) == 1)

  if is_normal_buf then
    if vim.fn.exists(':Bdelete') == 2 then
      vim.cmd('silent! Bdelete' .. bang)     -- requer Plug 'famiu/bufdelete.nvim'
    else
      vim.cmd('silent! bdelete' .. bang)     -- fallback nativo
    end
  else
    vim.cmd('silent! q' .. bang)             -- buffers especiais continuam com :q
  end
end, { bang = true })

-- Abreviações de linha de comando: :q -> :Q  e  :q! -> :Q!
vim.cmd([[
  cnoreabbrev <expr> q  (getcmdtype()==':' && getcmdline()=='q')  ? 'Q'  : 'q'
  cnoreabbrev <expr> q! (getcmdtype()==':' && getcmdline()=='q!') ? 'Q!' : 'q!'
]])

------------------------------------------------------------
-- 13. Buffers de Arquivos ---------------------------------
------------------------------------------------------------
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function()
    map('n', '<leader>r', ':w<CR>:!python3 %<CR>', { buffer = true })
    map('i', '<leader>r', '<Esc>:w<CR>:!python3 %<CR>', { buffer = true })
  end,
})

-- Define o espaçamento para arquivos JSON
vim.api.nvim_create_autocmd("FileType", {
  pattern = "json",
  callback = function()
    vim.opt_local.expandtab = true  -- usa espaços em vez de tabs
    vim.opt_local.shiftwidth = 3    -- número de espaços por indentação automática
    vim.opt_local.tabstop = 3       -- número de espaços que uma tab "vale"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "yaml", "yml" },
  callback = function()
    -- vim.opt_local.indentexpr = ""   -- <- chave
    -- vim.opt_local.indentkeys = ""   -- evita triggers de reindent
    vim.opt_local.autoindent = true
    vim.opt_local.smartindent = false
    vim.opt_local.cindent = false
    -- mantenha o espaço que você quer:
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})


vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.textwidth = 80
    vim.opt_local.conceallevel = 0
    vim.opt_local.spell = true
    vim.opt_local.spelllang = {'pt', 'en'}
  end,
})

------------------------------------------------------------
-- 14. Recordar folds automaticamente (ignora nofile) ----
------------------------------------------------------------
local remember = vim.api.nvim_create_augroup('remember_folds', { clear = true })

-- Salva a posição/folds ao sair de um buffer “normal”
vim.api.nvim_create_autocmd('BufWinLeave', {
  group = remember,
  pattern = '*',
  callback = function()
    if vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= '' then
      -- mkview pode falhar (por exemplo, em arquivos só-leitura), então uso pcall
      pcall(vim.cmd, 'silent! mkview')
    end
  end,
})

-- Restaura a posição/folds ao reabrir o buffer
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = remember,
  pattern = '*',
  callback = function()
    if vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= '' then
      pcall(vim.cmd, 'silent! loadview')
    end
  end,
})

---------------------------------------------------------------
-- 15. Air-line (setas ▸, tema “luna” e tabline integrada)  ---
---------------------------------------------------------------
-- Usa ícones/patch-fonts para as setas; certifique-se de ter Nerd Font.
vim.g.airline_powerline_fonts = 1

-- Tema escuro “luna”
vim.g.airline_theme = 'luna'

-- Caracteres de separação em formato seta
vim.g.airline_left_sep       = ''
vim.g.airline_left_alt_sep   = ''
vim.g.airline_right_sep      = ''
vim.g.airline_right_alt_sep  = ''

-- Habilita tabline do Airline
vim.g['airline#extensions#tabline#enabled'] = 1
-- (opcional) formatação padrão; altera se quiser outro estilo
vim.g['airline#extensions#tabline#formatter'] = 'default'

------------------------------------------------------------
-- Remover buffer *apenas* quando a janela dele for fechada
-- (não ao trocar de arquivo).
------------------------------------------------------------
local win_last_buf = {}

-- Guarda o buffer exibido em cada janela
vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
  callback = function()
    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_get_current_buf()
    win_last_buf[win] = buf
  end,
})

local function buffer_is_visible(bufnr)
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(w)
       and vim.api.nvim_win_get_buf(w) == bufnr then
      return true
    end
  end
  return false
end

local function smart_bdelete(bufnr, bang)
  if vim.bo[bufnr].buftype ~= '' then return end    -- só arquivos "normais"
  if vim.fn.buflisted(bufnr) == 0 then return end   -- já não listado
  local cmd = (vim.fn.exists(':Bdelete') == 2) and 'Bdelete' or 'bdelete'
  local suffix = (bang and '! ' or ' ') .. bufnr
  pcall(vim.cmd, 'silent! ' .. cmd .. suffix)
end

-- Quando uma janela é FECHADA, apaga o buffer que estava nela
vim.api.nvim_create_autocmd('WinClosed', {
  callback = function(args)
    local winid = tonumber(args.match) or 0        -- <afile> = id da janela fechada
    local bufnr = win_last_buf[winid]
    win_last_buf[winid] = nil
    if not bufnr or buffer_is_visible(bufnr) then return end
    smart_bdelete(bufnr, false)
  end
})

-- Adiciona :WQ e abrev. para :wq / :wq!
vim.api.nvim_create_user_command('WQ', function(opts)
  vim.cmd('write')
  vim.cmd(opts.bang and 'Q!' or 'Q')
end, { bang = true })

-- Abreviações de linha de comando
vim.cmd([[
  cnoreabbrev <expr> wq  (getcmdtype()==':' && getcmdline()=='wq')  ? 'WQ'  : 'wq'
  cnoreabbrev <expr> wq! (getcmdtype()==':' && getcmdline()=='wq!') ? 'WQ!' : 'wq!'
]])

-- Também cobre ZZ (save+quit) e ZQ (quit sem salvar)
vim.keymap.set('n', 'ZZ', ':WQ<CR>', { silent = true })
vim.keymap.set('n', 'ZQ', ':Q!<CR>', { silent = true })

------------------------------------------------------------
-- LaTeX
------------------------------------------------------------

vim.api.nvim_set_keymap('n', '<F5>', 
  ':w<CR>:!pdflatex -interaction=nonstopmode %<CR>', 
  { noremap = true, silent = false })

------------------------------------------------------------
-- Comando Teste
------------------------------------------------------------

vim.api.nvim_create_user_command('LuaTest', function(opts)
  vim.notify("Args passados: " .. (opts.largs or ""))  
end, {nargs = '*', range = true, desc = "Run selected Lua lines"})
