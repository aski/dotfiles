vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.have_nerd_font = true

vim.opt.number = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

vim.opt.breakindent = true
vim.opt.undofile = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 500

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 5

if vim.fn.has 'win32' == 1 then
  vim.opt.shellslash = true
end

vim.opt.winborder = 'rounded'

vim.opt.confirm = true

-- Disable unused remote providers to avoid :checkhealth warnings.
for _, p in ipairs { 'node', 'perl', 'python3', 'ruby' } do
  vim.g['loaded_' .. p .. '_provider'] = 0
end

vim.diagnostic.config {
  severity_sort = true,
  float = { source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = true,
}

local vault = vim.fs.joinpath(vim.env.HOME, 'Documents', 'Obsidian Vault')

-------------------------------------------------------------------------------
-- [[ KEY BINDINGS ]]
-------------------------------------------------------------------------------

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { desc = 'Clear search' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

for key, dir in pairs { left = 'h', right = 'l', up = 'k', down = 'j' } do
  vim.keymap.set('n', '<' .. key .. '>', ('<cmd>echo "Use %s to move!!"<CR>'):format(dir))
end

-------------------------------------------------------------------------------
-- [[ AUTO COMMANDS ]]
-------------------------------------------------------------------------------

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('aski.highlight_yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP keymaps',
  group = vim.api.nvim_create_augroup('aski.lsp_attach', { clear = true }),
  callback = function(args)
    local function map(keys, picker, desc, mode)
      vim.keymap.set(mode or 'n', keys, function()
        require('fzf-lua')[picker]()
      end, { buffer = args.buf, desc = 'LSP: ' .. desc })
    end

    map('grd', 'lsp_definitions', '[G]oto [D]efinition')
    map('grr', 'lsp_references', '[G]oto [R]eferences')
    map('gri', 'lsp_implementations', '[G]oto [I]mplementation')
    map('grt', 'lsp_typedefs', '[G]oto [T]ype definition')
    map('gO', 'lsp_document_symbols', 'Document symbols')
    map('grw', 'lsp_live_workspace_symbols', 'Workspace symbols')
    map('gra', 'lsp_code_actions', '[G]oto Code [A]ction', { 'n', 'x' })
  end,
})

-------------------------------------------------------------------------------
-- [[ PLUGINS ]]
-------------------------------------------------------------------------------

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup {
  spec = {
    {
      'tpope/vim-sleuth',
    },

    {
      'lewis6991/gitsigns.nvim',
      event = { 'BufReadPre', 'BufNewFile' },
      opts = {
        signs = {
          add = { text = '+' },
          change = { text = '~' },
          delete = { text = '_' },
          topdelete = { text = '‾' },
          changedelete = { text = '~' },
        },
      },
    },

    {
      'folke/which-key.nvim',
      event = 'VeryLazy',
      keys = {
        {
          '<leader>?',
          function()
            require('which-key').show { global = false }
          end,
          desc = 'Buffer Local Keymaps (which-key)',
        },
      },
      ---@module 'which-key'
      ---@type wk.Opts
      opts = {
        spec = {
          { '<leader>c', group = '[C]ode' },
          { '<leader>f', group = '[F]ind' },
          { '<leader>g', group = '[G]it' },
          { '<leader>o', group = '[O]bsidian' },
        },
      },
    },

    {
      'ibhagwan/fzf-lua',
      dependencies = { 'nvim-mini/mini.nvim' },
      -- Required to register the UI select handler.
      event = 'VeryLazy',

      ---@module 'fzf-lua'
      ---@type fzf-lua.Config
      opts = {},
      config = function(_, opts)
        local fzf = require 'fzf-lua'

        fzf.setup(opts)
        fzf.register_ui_select()
      end,

      keys = {
        {
          '<leader>ff',
          function()
            require('fzf-lua').vcs_files()
          end,
          desc = '[F]ind [F]iles in project directory',
        },
        {
          '<leader>fg',
          function()
            require('fzf-lua').live_grep()
          end,
          desc = '[F]ind by [G]repping in project directory',
        },
        {
          '<leader>fk',
          function()
            require('fzf-lua').keymaps()
          end,
          desc = '[F]ind [K]eymaps',
        },
        {
          '<leader>fd',
          function()
            require('fzf-lua').diagnostics_document()
          end,
          desc = '[F]ind [D]iagnostic',
        },
        {
          '<leader>fh',
          function()
            require('fzf-lua').helptags()
          end,
          desc = '[F]ind [H]elp',
        },
        {
          '<leader>fo',
          function()
            require('fzf-lua').oldfiles()
          end,
          desc = '[F]ind [O]ld Files',
        },
        {
          '<leader>fr',
          function()
            require('fzf-lua').resume()
          end,
          desc = '[F]ind [R]esume',
        },
        {
          '<leader>fw',
          function()
            require('fzf-lua').grep_cword()
          end,
          desc = '[F]ind current [W]ord',
        },
        {
          '<leader>/',
          function()
            require('fzf-lua').lgrep_curbuf()
          end,
          desc = '[/] Live grep in current buffer',
        },
        {
          '<leader><leader>',
          function()
            require('fzf-lua').buffers()
          end,
          desc = 'Find existing buffers',
        },
        {
          '<leader>fc',
          function()
            require('fzf-lua').files { cwd = vim.fn.stdpath 'config' }
          end,
          desc = '[F]ind in Neovim [C]onfig',
        },
        {
          '<leader>fb',
          function()
            require('fzf-lua').git_branches()
          end,
          desc = '[F]ind Git [B]ranch',
        },
      },
    },

    {
      'stevearc/conform.nvim',
      keys = {
        {
          '<leader>cf',
          function()
            require('conform').format { async = true }
          end,
          mode = { 'n', 'x' },
          desc = '[C]ode [F]ormat',
        },
      },
      ---@module 'conform'
      ---@type conform.setupOpts
      opts = {
        notify_on_error = false,
        default_format_opts = {
          lsp_format = 'fallback',
        },
        formatters_by_ft = {
          json = { 'prettier' },
          lua = { 'stylua' },
          python = { 'autopep8' },
          sh = { 'shfmt' },
          xml = { lsp_format = 'fallback' },
          yaml = { 'prettier' },
          markdown = { 'prettier' },
          ['_'] = { 'trim_whitespace', 'trim_newlines' },
        },
        formatters = {
          stylua = {
            prepend_args = { '--indent-type', 'Spaces', '--indent-width', '2' },
          },
        },
      },
      init = function()
        vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()"
      end,
    },

    {
      'folke/tokyonight.nvim',
      lazy = false,
      priority = 1000,
      config = function()
        vim.cmd.colorscheme 'tokyonight-night'
      end,
    },

    {
      'folke/todo-comments.nvim',
      event = 'VimEnter',
      dependencies = { 'nvim-lua/plenary.nvim' },
      ---@module 'todo-comments'
      ---@type TodoOptions
      opts = { signs = false },
    },

    {
      'nvim-mini/mini.nvim',
      config = function()
        require('mini.ai').setup { n_lines = 500 }
        require('mini.surround').setup()
        require('mini.icons').setup()
        require('mini.bracketed').setup()
        require('mini.input').setup()

        local statusline = require 'mini.statusline'
        statusline.setup {
          use_icons = vim.g.have_nerd_font,
        }

        ---@diagnostic disable-next-line: duplicate-set-field
        statusline.section_location = function()
          return '%2l:%-2v'
        end
      end,
    },

    {
      'nvim-treesitter/nvim-treesitter',
      dependencies = 'mason-org/mason.nvim',
      branch = 'main',
      lazy = false,
      build = ':TSUpdate',
      config = function()
        require('nvim-treesitter').install {
          'bash',
          'c',
          'html',
          'javascript',
          'jinja',
          'jinja_inline',
          'json',
          'lua',
          'markdown',
          'markdown_inline',
          'python',
          'ruby',
          'vim',
          'vimdoc',
          'xml',
          'yaml',
        }

        vim.treesitter.language.register('jinja', 'jinja2')
        vim.treesitter.language.register('yaml', 'yaml.ansible')

        vim.api.nvim_create_autocmd('FileType', {
          group = vim.api.nvim_create_augroup('aski.treesitter', { clear = true }),
          callback = function(args)
            local filetype = vim.bo[args.buf].filetype
            if pcall(vim.treesitter.start, args.buf) and filetype ~= 'ruby' and filetype ~= 'xml' then
              vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end,
        })
      end,
    },

    {
      'mason-org/mason.nvim',
      config = function()
        require('mason').setup()
        local mr = require 'mason-registry'
        local packages = {
          'ansible-lint',
          'autopep8',
          'hadolint',
          'prettier',
          'shellcheck',
          'shfmt',
          'stylua',
          'tree-sitter-cli',
          'xmlformatter',
        }
        mr.refresh(function()
          for _, package_name in ipairs(packages) do
            local ok, pkg = pcall(mr.get_package, package_name)
            if ok then
              if not pkg:is_installed() then
                pkg:install():once('closed', function()
                  vim.schedule(function()
                    if pkg:is_installed() then
                      vim.notify('[Mason] Package installed: ' .. package_name, vim.log.levels.INFO)
                    else
                      vim.notify('[Mason] Package failed to install: ' .. package_name, vim.log.levels.WARN)
                    end
                  end)
                end)
              end
            else
              vim.schedule(function()
                vim.notify('[Mason] Package not found: ' .. package_name, vim.log.levels.WARN)
              end)
            end
          end
        end)
      end,
    },

    {
      'mfussenegger/nvim-lint',
      event = { 'BufReadPre', 'BufNewFile' },
      config = function()
        local lint = require 'lint'
        lint.linters_by_ft = {
          dockerfile = { 'hadolint' },
        }

        vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
          group = vim.api.nvim_create_augroup('aski.lint', { clear = true }),
          callback = function()
            require('lint').try_lint()
          end,
        })
      end,
    },

    {
      'saghen/blink.cmp',
      version = '1.*',
      dependencies = 'rafamadriz/friendly-snippets',
      event = 'VimEnter',
      ---@module 'blink.cmp'
      ---@type blink.cmp.Config
      opts = {
        sources = {
          per_filetype = {
            lua = { inherit_defaults = true, 'lazydev' },
          },
          providers = {
            lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          },
        },
      },
    },

    {
      'neovim/nvim-lspconfig',
      dependencies = {
        'mason-org/mason.nvim',
        'mason-org/mason-lspconfig.nvim',
        'saghen/blink.cmp',
      },
      event = { 'BufReadPre', 'BufNewFile' },
      config = function()
        require('mason').setup()

        local servers = { 'ansiblels', 'bashls', 'dockerls', 'lemminx', 'lua_ls', 'marksman', 'yamlls' }

        require('mason-lspconfig').setup { ensure_installed = servers, automatic_enable = false }

        vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
        vim.lsp.config('lemminx', {
          on_init = function(client)
            -- disable strange lsp-based syntax highlights for xml
            client.server_capabilities.semanticTokensProvider = nil
          end,
        })
        vim.lsp.enable(servers)
      end,
    },

    {
      'obsidian-nvim/obsidian.nvim',
      version = '*',
      event = {
        'BufReadPre ' .. vault .. '/*.md',
        'BufNewFile ' .. vault .. '/*.md',
      },
      cmd = 'Obsidian',
      ---@module 'obsidian'
      ---@type obsidian.config
      opts = {
        legacy_commands = false,
        picker = {
          name = 'fzf-lua',
        },
        workspaces = {
          {
            name = 'personal',
            path = vault,
          },
        },
      },
      keys = {
        {
          '<leader>ot',
          '<cmd>Obsidian today<cr>',
          desc = "[O]bsidian: [T]oday's Note",
        },
      },
    },

    {
      'NeogitOrg/neogit',
      dependencies = {
        'ibhagwan/fzf-lua',
        'nvim-lua/plenary.nvim',
        'CoreyKaylor/diffbandit.nvim',
      },
      cmd = 'Neogit',
      keys = {
        {
          '<leader>gg',
          '<cmd>Neogit<cr>',
          desc = 'Neo[G]it [G]UI',
        },
      },
      ---@module 'neogit'
      ---@type NeogitConfig
      opts = {
        graph_style = 'unicode',
        integrations = {
          fzf_lua = true,
          diffview = true,
        },
      },
    },

    {
      'folke/lazydev.nvim',
      ft = 'lua',
      ---@module 'lazydev'
      ---@type lazydev.Config
      opts = {},
    },

    {
      'stevearc/oil.nvim',
      ---@module 'oil'
      ---@type oil.SetupOpts
      opts = {},
    },

    {
      'smart-splits-nvim/smart-splits.nvim',
      lazy = false,
      dependencies = {
        {
          'smart-splits-nvim/backend-kitty',
          build = './kitten/install_relative_resize.lua',
          opts = {},
        },
      },
      keys = {
        {
          '<A-h>',
          function()
            require('smart-splits').move_cursor_left()
          end,
          desc = 'Move focus to the left window',
        },
        {
          '<A-j>',
          function()
            require('smart-splits').move_cursor_down()
          end,
          desc = 'Move focus to the lower window',
        },
        {
          '<A-k>',
          function()
            require('smart-splits').move_cursor_up()
          end,
          desc = 'Move focus to the upper window',
        },
        {
          '<A-l>',
          function()
            require('smart-splits').move_cursor_right()
          end,
          desc = 'Move focus to the right window',
        },
      },
      ---@module 'smart-splits'
      ---@type SmartSplitsSetupOpts
      opts = {
        mux = {
          backend = 'smart-splits-backend-kitty',
          warn_if_unusable = false,
        },
      },
    },

    {
      'OXY2DEV/markview.nvim',
      lazy = false,
      dependencies = { 'saghen/blink.cmp' },
      opts = {
        preview = {
          icon_provider = 'mini',
        },
      },
    },

    {
      'CoreyKaylor/diffbandit.nvim',
      -- Optional: fetch the ~250 KB prebuilt Rust core (pure Lua works without this)
      build = ':DiffBandit native install',
      cmd = { 'DiffBandit', 'DiffBanditLaunch' },
      opts = {},
    },
  },

  install = { colorscheme = { 'tokyonight-night' } },
  checker = { enabled = true },
}

-- vim: ts=2 sts=2 sw=2 et
