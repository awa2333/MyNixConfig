{
  lib,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf (config.currentNeovim == "nixvim") {
    programs = {
      nixvim =
        let
          mkLuaClosure' =
            arg: body:
            builtins.replaceStrings [ "--[[ @ARGS@ ]]" "-- @BODY@" ] [ arg body ] /* lua */ ''
              (function()
              	return function(--[[ @ARGS@ ]])
              		-- @BODY@
              	end
              end)()
            '';
          mkLuaClosure = mkLuaClosure' "";
        in
        {
          enable = true;
          viAlias = true;
          vimAlias = true;
          vimdiffAlias = true;
          defaultEditor = true;
          extraPackages = with pkgs; [
            mermaid-cli
            tectonic
            ripgrep
            ghostscript_headless
            tree-sitter
            shfmt
            shellcheck-minimal
            biome
            yamlfmt
            nixfmt
            deadnix
            statix
          ];
          extraPlugins = with pkgs.vimPlugins; [
            onedarkpro-nvim
          ];
          globals = {
            mapleader = " ";
          };
          opts = {
            number = true;
            relativenumber = true;
            shiftwidth = 2;
            tabstop = 2;
            softtabstop = 2;
            expandtab = true;
            undofile = true;
            cursorline = true;
            hlsearch = false;
            incsearch = true;
            signcolumn = "yes";
            wrap = false;
            autoindent = true;
            showmode = false;
          };
          keymaps = [
            {
              mode = "n";
              key = "<leader>r";
              action = {
                __raw = mkLuaClosure ''
                  	local cwd = vim.fn.getcwd()
                  	local home = vim.uv.os_homedir()
                  	if cwd == home then
                  		require("persistence").load({ last = true })
                  	else
                  		require("persistence").load()
                  	end
                '';
              };
              options = {
                desc = "Restore Session";
              };
            }
            {
              mode = "n";
              key = "<S-Tab>";
              action = "<cmd>BufferLineCyclePrev<CR>";
              options = {
                desc = "Prev Buffer";
              };
            }
            {
              mode = "n";
              key = "<Tab>";
              action = "<cmd>BufferLineCycleNext<CR>";
              options = {
                desc = "Next Buffer";
              };
            }
            {
              mode = "n";
              key = "<C-j>";
              action = "<C-w>j";
              options = {
                desc = "Go to lower window";
              };
            }
            {
              mode = "n";
              key = "<C-k>";
              action = "<C-w>k";
              options = {
                desc = "Go to upper window";
              };
            }
            {
              mode = "n";
              key = "<C-l>";
              action = "<C-w>l";
              options = {
                desc = "Go to right window";
              };
            }
            {
              mode = "n";
              key = "<C-h>";
              action = "<C-w>h";
              options = {
                desc = "Go to left window";
              };
            }
            {
              mode = [
                "n"
                "x"
                "o"
              ];
              key = "s";
              action = {
                __raw = mkLuaClosure ''
                  	require("flash").jump()
                '';
              };
              options = {
                desc = "Flash Jump";
              };
            }
            {
              mode = [
                "n"
                "x"
                "o"
              ];
              key = "S";
              action = {
                __raw = mkLuaClosure ''
                  	require("flash").treesitter()
                '';
              };
              options = {
                desc = "Flash Treesitter";
              };
            }
            {
              mode = [ "n" ];
              key = "<leader>-";
              action = ":lua require('oil').toggle_float()<CR>";
              options = {
                desc = "Open Oil Float";
              };
            }
            {
              mode = [ "n" ];
              key = "<leader>e";
              action = ":lua Snacks.explorer()<CR>";
              options = {
                desc = "File Explorer";
              };
            }
            {
              mode = [ "n" ];
              key = "<leader>.";
              action = ":lua Snacks.scratch()<CR>";
              options = {
                desc = "Toggle Scratch Buffer";
              };
            }
            {
              mode = "n";
              key = "<leader>z";
              action = ":lua Snacks.zen.zoom()<CR>";
              options = {
                desc = "Toggle Zoom";
              };
            }
            {
              mode = "n";
              key = "<leader>fh";
              action = ":lua Snacks.picker.help()<CR>";
              options = {
                desc = "Find Recent Files";
              };
            }
            {
              mode = "n";
              key = "<leader>fr";
              action = ":lua Snacks.picker.recent()<CR>";
              options = {
                desc = "Find Recent Files";
              };
            }
            {
              mode = "n";
              key = "<leader>fb";
              action = ":lua Snacks.picker.buffers()<CR>";
              options = {
                desc = "Find buffers";
              };
            }
            {
              mode = "n";
              key = "<leader>fg";
              action = ":lua Snacks.picker.grep()<CR>";
              options = {
                desc = "Grep (Live)";
              };
            }
            {
              mode = "n";
              key = "<leader>ft";
              action = ":lua Snacks.picker.todo_comments()<CR>";
              options = {
                desc = "Find Todo";
              };
            }
            {
              mode = "n";
              key = "<leader>ff";
              action = ":lua Snacks.picker.files()<CR>";
              options = {
                desc = "Find Files";
              };
            }
            {
              mode = "n";
              key = "<leader>x";
              action = {
                __raw = mkLuaClosure ''
                  	require("bufdelete").bufdelete(0, false)
                '';
              };
              options = {
                desc = "Close Buffer";
              };
            }
            {
              mode = [ "n" ];
              key = "<leader>tf";
              action = {
                __raw = mkLuaClosure ''
                  Snacks.terminal()
                '';
              };
              options = {
                desc = "New floating term";
              };
            }
            {
              mode = [
                "n"
                "t"
              ];
              key = "<leader>h";
              action = {
                __raw = mkLuaClosure ''
                  Snacks.terminal(nil, {
                  	win = {
                  		position = "bottom",
                  		height = 0.3,
                  	},
                  })
                '';
              };
              options = {
                desc = "New horizontal term";
              };
            }
            {
              mode = [
                "n"
                "t"
              ];
              key = "<leader>v";
              action = {
                __raw = mkLuaClosure ''
                  Snacks.terminal(nil, {
                  	win = {
                  		position = "right",
                  		width = 0.4,
                  	},
                  })
                '';
              };
              options = {
                desc = "New vertical term";
              };
            }
          ];
          plugins = {
            lsp = {
              enable = true;
              servers = {
                nixd = {
                  enable = true;
                };
                yamlls = {
                  enable = true;
                };
                marksman = {
                  enable = true;
                };
                taplo = {
                  enable = true;
                };
                bashls = {
                  enable = true;
                };
                rumdl = {
                  enable = true;
                };
                tinymist = {
                  enable = true;
                  package = null;
                };
                ruff = {
                  enable = true;
                  package = null;
                };
                pyrefly = {
                  enable = true;
                  package = null;
                };
                hls = {
                  enable = true;
                  package = null;
                  installGhc = false;
                };
                r_language_server = {
                  enable = true;
                  package = null;
                };
                texlab = {
                  enable = true;
                  package = null;
                };
              };
            };
            lint = {
              enable = true;
              lintersByFt = {
                nix = [
                  "deadnix"
                  "statix"
                ];
                python = [ "ruff" ];
              };
              autoInstall = {
                enableWarnings = false;
              };
            };
            which-key = {
              enable = true;
            };
            blink-cmp = {
              enable = true;
              settings = {
                signature = {
                  enabled = true;
                  trigger = {
                    show_on_keyword = true;
                    show_on_insert = true;
                  };
                };
                keymap = {
                  preset = "none";
                  "<CR>" = [
                    "accept"
                    "fallback"
                  ];
                  "<Tab>" = [
                    "select_next"
                    "snippet_forward"
                    "fallback"
                  ];
                  "<S-Tab>" = [
                    "select_prev"
                    "snippet_backward"
                    "fallback"
                  ];
                };
                sources = {
                  default = [
                    "lsp"
                    "path"
                    "snippets"
                    "buffer"
                    "ripgrep"
                  ];
                  providers = {
                    ripgrep = {
                      module = "blink-ripgrep";
                      name = "Ripgrep";
                    };
                  };
                };
              };
            };
            blink-pairs = {
              enable = true;
            };
            blink-ripgrep = {
              enable = true;
            };
            treesitter = {
              enable = true;
              highlight = {
                enable = true;
              };
              indent = {
                enable = true;
              };
            };
            better-escape = {
              enable = true;
            };
            lsp-lines = {
              enable = true;
            };
            conform-nvim = {
              enable = true;
              autoInstall = {
                enableWarnings = false;
              };
              settings = {
                formatters_by_ft = {
                  sh = [ "shfmt" ];
                  nix = [
                    "nixfmt"
                    "injected"
                  ];
                  lua = [
                    "stylua"
                  ];
                  yaml = [ "yamlfmt" ];
                  toml = [ "taplo" ];
                  json = [ "biome" ];
                  jsonc = [ "biome" ];
                  markdown = [
                    "rumdl"
                    "injected"
                  ];
                  typst = [
                    "typstyle"
                    "injected"
                  ];
                  bibtex = [ "bibtex-tidy" ];
                  python = [
                    "ruff_organize_imports"
                    "ruff_format"
                  ];
                  haskell = [ "fourmolu" ];
                  r = [ "air" ];
                };
                formatters = {
                  injected = {
                    options = {
                      ignore_errors = true;
                    };
                  };
                };
                format_on_save = {
                  timeout_ms = 500;
                  lsp_format = "fallback";
                };
              };
            };
            treesitter-context = {
              enable = true;
              settings = {
                line_numbers = true;
                max_lines = 3;
              };
            };
            lualine = {
              enable = true;
            };
            mini-icons = {
              enable = true;
              mockDevIcons = true;
            };
            friendly-snippets = {
              enable = true;
            };
            snacks = {
              enable = true;
              settings = {
                statuscolumn = {
                  enabled = true;
                };
                dashboard = {
                  enabled = true;
                  sections = [
                    { section = "header"; }
                    {
                      section = "keys";
                      gap = 1;
                      padding = 1;
                    }
                  ];
                };
                bigfile = {
                  enabled = true;
                };
                quickfile = {
                  enabled = true;
                };
                words = {
                  enabled = true;
                };
                notifier = {
                  enabled = true;
                };
                input = {
                  enabled = true;
                };
                explorer = {
                  enabled = true;
                };
                image = {
                  enabled = true;
                };
                picker = {
                  enabled = true;
                  db = {
                    sqlite3_path = "${pkgs.sqlite.out}/lib/libsqlite3.so";
                  };
                  sources = {
                    explorer = {
                      win = {
                        list = {
                          keys = {
                            "o" = "confirm";
                            "O" = "explorer_open";
                          };
                        };
                      };
                    };
                  };
                };
                scope = {
                  enabled = true;
                };
                scroll = {
                  enabled = true;
                };
                indent = {
                  enabled = true;
                  hl = "SnacksIndent";
                };
                scratch = {
                  enabled = true;
                };
                zen = {
                  zoom = {
                    toggles = {
                      dim = true;
                    };
                  };
                };
              };
            };
            typst-preview = {
              enable = true;
            };
            bufferline = {
              enable = true;
              settings = {
                options = {
                  mode = "buffers";
                  always_show_bufferline = false;
                  show_buffer_icons = true;
                  show_close_icon = false;
                  show_buffer_close_icons = false;
                  indicator = {
                    style = "icon";
                  };
                  diagnostics = "nvim_lsp";
                };
              };
            };
            oil = {
              enable = true;
            };
            gitsigns = {
              enable = true;
            };
            flash = {
              enable = true;
            };
            nvim-surround = {
              enable = true;
            };
            todo-comments = {
              enable = true;
            };
            direnv = {
              enable = true;
            };
            lastplace = {
              enable = true;
            };
            persistence = {
              enable = true;
            };
            bufdelete = {
              enable = true;
            };
            render-markdown = {
              enable = true;
              settings = {
                enabled = true;
                debounce = 100;
                bullet = {
                  icons = [
                    "◆ "
                    "• "
                    "• "
                  ];
                  right_pad = 1;
                };
                code = {
                  above = " ";
                  below = " ";
                  border = "thick";
                  language_pad = 2;
                  left_pad = 2;
                  position = "right";
                  right_pad = 2;
                  sign = false;
                  width = "block";
                };
                heading = {
                  border = true;
                  icons = [
                    "1 "
                    "2 "
                    "3 "
                    "4 "
                    "5 "
                    "6 "
                  ];
                  position = "inline";
                  sign = false;
                  width = "full";
                };
                render_modes = true;
                latex = {
                  enabled = false;
                };
              };
            };
            peek = {
              enable = true;
              settings = {
                close_on_bdelete = false;
                app = "browser";
                auto_load = true;
              };
            };
            lean = {
              enable = true;
              settings = {
                abbreviations = {
                  enable = true;
                };
                ft = {
                  default = "lean";
                };
                infoview = {
                  horizontal_position = "top";
                  indicators = "always";
                  separate_tab = true;
                };
                lsp = {
                  enable = true;
                };
                mappings = true;
                progress_bars = {
                  enable = true;
                };
                stderr = {
                  on_lines = {
                    __raw = mkLuaClosure' "lines" ''
                      	vim.notify(lines)
                    '';
                  };
                };
              };
              lazyLoad = {
                settings = {
                  ft = "lean";
                };
              };
            };
            lz-n = {
              enable = true;
            };
            colorizer = {
              enable = true;
              settings = {
                user_default_options = {
                  names = false;
                  RGB = true;
                  RRGGBB = true;
                  RRGGBBAA = true;
                  mode = "background";
                };
              };
            };
          };
          colorscheme = "onedark";
          extraConfigLua = ''
            require("onedarkpro").setup({
            	styles = {
            		comments = "italic",
            		keyworks = "italic",
            	},
            })
          '';
          diagnostic = {
            settings = {
              virtual_text = true;
              virtual_lines = {
                only_current_line = true;
              };
            };
          };
          dependencies = {
            lean = {
              enable = false;
            };
          };
        };
    };
  };
}
