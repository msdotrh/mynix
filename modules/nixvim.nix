{ lib, pkgs, ... }:
{
  programs.nvf = {
    enable = true;
    settings.vim = {

      theme = {
        enable = true;
        name = "tokyonight";
        style = "night";
        transparent = false;
      };

      viAlias = true;
      vimAlias = true;

      extraPackages = with pkgs; [
        clang-tools
        fd
        lua-language-server
        nixd
        ripgrep
        wl-clipboard
      ];

      globals.mapleader = " ";
      globals.maplocalleader = "\\";

      opts = {
        autoindent = true;
        number = true;
        relativenumber = true;
        mouse = "a";
        clipboard = "unnamedplus";
        breakindent = true;
        undofile = true;
        ignorecase = true;
        smartcase = true;
        signcolumn = "yes";
        updatetime = 250;
        termguicolors = true;
        expandtab = true;
        smartindent = true;
        cindent = true;
        shiftwidth = 2;
        tabstop = 2;
        timeoutlen = 300;
        completeopt = [
          "menu"
          "menuone"
          "noselect"
        ];
        splitbelow = true;
        splitright = true;
      };

      keymaps = [
        {
          mode = "i";
          key = "<C-BS>";
          action = "<C-W>";
          desc = "Delete previous word";
        }
        {
          mode = "n";
          key = "<Esc>";
          action = "<cmd>nohlsearch<cr>";
          desc = "Clear search highlight";
        }
        {
          mode = "n";
          key = "<leader>w";
          action = "<cmd>write<cr>";
          desc = "Write file";
        }
        {
          mode = "n";
          key = "<leader>q";
          action = "<cmd>quit<cr>";
          desc = "Quit window";
        }
        {
          mode = "n";
          key = "<leader>e";
          action = "<cmd>lua Snacks.explorer()<cr>";
          desc = "File explorer";
        }
        {
          mode = "n";
          key = "<leader>ff";
          action = "<cmd>lua Snacks.picker.files()<cr>";
          desc = "Find files";
        }
        {
          mode = "n";
          key = "<leader>fg";
          action = "<cmd>lua Snacks.picker.grep()<cr>";
          desc = "Search text";
        }
        {
          mode = "n";
          key = "<leader>fb";
          action = "<cmd>lua Snacks.picker.buffers()<cr>";
          desc = "Find buffers";
        }
        {
          mode = "n";
          key = "<leader>fh";
          action = "<cmd>lua Snacks.picker.help()<cr>";
          desc = "Search help";
        }
        {
          mode = "n";
          key = "<leader>rn";
          action = "<cmd>lua vim.lsp.buf.rename()<cr>";
          desc = "Rename symbol";
        }
        {
          mode = "n";
          key = "<leader>ca";
          action = "<cmd>lua vim.lsp.buf.code_action()<cr>";
          desc = "Code action";
        }
        {
          mode = "n";
          key = "gd";
          action = "<cmd>lua vim.lsp.buf.definition()<cr>";
          desc = "Go to definition";
        }
        {
          mode = "n";
          key = "K";
          action = "<cmd>lua vim.lsp.buf.hover()<cr>";
          desc = "Hover documentation";
        }
      ];

      lsp = {
        enable = true;
        formatOnSave = true;
      };

      diagnostics = {
        enable = true;
        config = {
          signs = true;
          underline = true;
          update_in_insert = false;
          virtual_text = {
            spacing = 2;
            prefix = "●";
            source = "if_many";
          };
        };
      };

      autopairs.nvim-autopairs = {
        enable = true;
        setupOpts.check_ts = true;
      };

      languages = {
        enableTreesitter = true;
        enableFormat = true;
        clang = {
          enable = true;
          format = {
            enable = true;
            type = [ "clang-format" ];
          };
        };
        lua = {
          enable = true;
          format = {
            enable = true;
            type = [ "stylua" ];
          };
        };
        nix = {
          enable = true;
          lsp.servers = [ "nixd" ];
          format = {
            enable = true;
            type = [ "nixfmt" ];
          };
        };
      };
      git.gitsigns.enable = true;
      binds.whichKey.enable = true;
      visuals.nvim-web-devicons.enable = true;
      telescope.enable = true;
      snippets.luasnip.enable = true;
      autocomplete.blink-cmp = {
        enable = true;
        setupOpts = {
          keymap = {
            preset = "super-tab";
            "<Tab>" = lib.mkForce [
              "select_and_accept"
              "snippet_forward"
              "fallback"
            ];
          };
          appearance.nerd_font_variant = "mono";
          completion.documentation.auto_show = false;
          snippets.preset = "luasnip";
          sources.default = [
            "lsp"
            "path"
            "snippets"
            "buffer"
          ];
          fuzzy.implementation = "prefer_rust_with_warning";
        };
      };
      presence.cord-nvim.enable = true;
      ui.noice = {
        enable = true;
        setupOpts.cmdline = {
          enabled = true;
          view = "cmdline";
        };
      };

      startPlugins = with pkgs.vimPlugins; [
        snacks-nvim
        overseer-nvim
        kanagawa-nvim
        rainbow-delimiters-nvim
        github-nvim-theme
        vim-one
        transparent-nvim
        compiler-nvim
      ];

      luaConfigPost = ''
                       require("kanagawa").setup({})
                       require("transparent").setup({})

                       require("luasnip.loaders.from_vscode").lazy_load()
                       require("luasnip.loaders.from_lua").lazy_load({ paths = vim.fn.stdpath("config") .. "/snippets" })

                       
        vim.lsp.config("clangd", {
          cmd = {
            "clangd",
            "-j=4",
            "--completion-style=detailed",
            "--enable-config",
            "--fallback-style=Google",
          },
          init_options = {
            fallbackFlags = { "-std=c++23" },
          },
          capabilities = {
            textDocument = {
              completion = {
                completionItem = { snippetSupport = false },
              },
            },
          },
        })

                       vim.api.nvim_create_autocmd("FileType", {
                         pattern = { "bash", "c", "cpp", "lua", "nix", "python", "vim", "help" },
                         callback = function(event) vim.treesitter.start(event.buf) end,
                       })

                       require("snacks").setup({
                         bigfile = { enabled = true },
                         dashboard = {
                           enabled = true,
                           preset = {
                             header = [[
                __
                /\\ \ ___ ___ ____ _ __
                \\ \ \___ /' __` __`\ /',__\\
                /\ \ /\ \/\ \/\__, `\__\ \ /
                \\ \_\ \_\ \/\____/\_\\ \_\
                \/_/\/_/\/_/\/___/\/_/ \/_/
                             ]],
                           },
                           sections = {
                             { section = "header" },
                             { section = "keys", gap = 1, padding = 1 },
                           },
                         },
                         explorer = { enabled = true },
                         indent = { enabled = true },
                         input = { enabled = true },
                         picker = { enabled = true },
                         notifier = { enabled = true },
                         quickfile = { enabled = true },
                         scope = { enabled = true },
                         scroll = { enabled = true },
                         statuscolumn = { enabled = true },
                         words = { enabled = true },
                       })
                       require("overseer").setup({
                         task_list = { direction = "bottom", min_height = 25, max_height = 25, default_detail = 1 },
                       })
      '';
    };
  };
}
