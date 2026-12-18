{...}: {
  flake.modules.homeManager.neovim = {pkgs, ...}: {
    programs.nvf = {
      enable = true;
      settings = {
        vim.viAlias = true;
        vim.vimAlias = true;

        # ── Theme ────────────────────────────────────────────────────────
        vim.theme = {
          enable = true;
          name = "solarized";
          style = "dark";
        };

        # ── Core ─────────────────────────────────────────────────────────
        vim.lsp = {
          enable = true;
          lightbulb.enable = true;
          trouble.enable = true;
        };

        vim.telescope.enable = true;

        # ── Git ──────────────────────────────────────────────────────────
        vim.git.gitsigns.enable = true;
        vim.git.neogit.enable = true;

        # ── Keybind helper / editing utilities ──────────────────────────
        vim.binds.whichKey.enable = true;
        vim.utility.surround.enable = true;
        vim.utility.direnv.enable = true;
        vim.utility.yazi-nvim = {
          enable = true;
          mappings.openYazi = "<leader>e";
        };
        vim.ui.illuminate.enable = true;

        vim.autocomplete.blink-cmp = {
          enable = true;
          friendly-snippets.enable = true;
        };
        vim.luaConfigRC.lsp = ''
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename)
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action)
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition)
          vim.keymap.set('n', 'gI', vim.lsp.buf.implementation)
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration)
          vim.keymap.set('n', '<leader>D', vim.lsp.buf.type_definition)
          vim.keymap.set('n', 'K', vim.lsp.buf.hover)
          vim.keymap.set('n', '<leader>k', vim.lsp.buf.signature_help)
        '';

        vim.utility.smart-splits.enable = true;
        vim.luaConfigRC.smart-splits = ''
          -- autodetection checks $TERM_PROGRAM == "tmux", which tmux never
          -- sets (Ghostty leaves it as "ghostty"), so force it instead --
          -- but only inside tmux, otherwise it warns about a missing pane ID.
          vim.g.smart_splits_multiplexer_integration = vim.env.TMUX and 'tmux' or false

          local ss = require('smart-splits')
          vim.keymap.set('n', '<M-h>', ss.move_cursor_left)
          vim.keymap.set('n', '<M-j>', ss.move_cursor_down)
          vim.keymap.set('n', '<M-k>', ss.move_cursor_up)
          vim.keymap.set('n', '<M-l>', ss.move_cursor_right)
        '';

        vim.statusline.lualine = {
          enable = true;
          setupOpts.options.theme = "auto";
        };

        vim.clipboard = {
          enable = true;
          registers = "unnamedplus";
          providers.wl-copy.enable = true;
        };

        vim.searchCase = "smart";
        vim.hideSearchHighlight = true; # sets hlsearch = false
        vim.lineNumberMode = "relNumber"; # sets number + relativenumber
        vim.opts = {
          splitbelow = true;
          splitright = true;
          breakindent = true;
          undofile = true;
          cursorline = true;
          cursorlineopt = "number";
          inccommand = "split";
          signcolumn = "yes";
          writebackup = false;
          completeopt = "menuone,noselect";
        };

        vim.visuals.nvim-web-devicons.enable = true;
        vim.visuals.fidget-nvim.enable = true;
        vim.visuals.nvim-cursorline.enable = true;
        vim.visuals.indent-blankline.enable = true;
        vim.autopairs.nvim-autopairs.enable = true;
        vim.comments.comment-nvim.enable = true;
        vim.spellcheck = {
          enable = true;
          languages = ["en" "de"];
        };

        # ── Treesitter ────────────────────────────────────────────────────
        vim.treesitter = {
          enable = true;
          grammars = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
            json
            yaml
            toml
            markdown
          ];
        };

        # ── Language modules ──────────────────────────────────────────────
        vim.languages = {
          enableTreesitter = true;
          enableFormat = true;

          nix.enable = true;
          nix.lsp.enable = true;
          nix.format.enable = true;

          python.enable = true;
          python.lsp.enable = true;
          python.format.enable = true;

          clang.enable = true;
          clang.lsp.enable = true;
          clang.format.enable = true;

          rust.enable = true;
          rust.lsp.enable = true;
          rust.format.enable = true;

          lua.enable = true;
          lua.lsp.enable = true;
          lua.format.enable = true;

          bash.enable = true;
          bash.lsp.enable = true;
          bash.format.enable = true;

          tex.enable = true;
          tex.lsp.enable = true;
          tex.format.enable = true;

          typst.enable = true;
          typst.lsp.enable = true;
          typst.format.enable = true;
        };

        # ── Extra packages ────────────────────────────────────────────────
        vim.extraPackages = with pkgs; [
          # LSP servers
          nil
          pyright
          clang-tools
          rust-analyzer
          lua-language-server
          bash-language-server
          texlab
          tinymist
          ansible-language-server
          # formatters
          nixfmt
          black
          stylua
          shfmt
          rustfmt
          jq
          # latexindent is bundled in texlive
          # texlive.combined.scheme-medium
          # Ansible
          ansible-lint
        ];

        # ── Formatting ────────────────────────────────────────────────────
        vim.formatter.conform-nvim = {
          enable = true;
          setupOpts = {
            formatters_by_ft = {
              nix = ["nixfmt"];
              python = ["black"];
              c = ["clang_format"];
              cpp = ["clang_format"];
              rust = ["rustfmt"];
              lua = ["stylua"];
              sh = ["shfmt"];
              bash = ["shfmt"];
              json = ["jq"];
              tex = ["latexindent"];
              # typst formatting is handled by tinymist via the language module
              "_" = ["trim_whitespace"];
            };
          };
        };

        # ── Org mode ──────────────────────────────────────────────────────
        # Files live in Nextcloud so they sync (and work with Orgzly/Beorg).
        # Default keymaps use the <leader>o prefix: <leader>oa agenda,
        # <leader>oc capture, <leader>ot tags, cit cycle TODO state, ...
        vim.notes.orgmode = {
          enable = true;
          setupOpts = {
            org_agenda_files = ["~/nextcloud/org/**/*"];
            org_default_notes_file = "~/nextcloud/org/inbox.org";
            org_todo_keywords = ["TODO(t)" "NEXT(n)" "WAITING(w)" "|" "DONE(d)" "CANCELLED(c)"];
            org_log_done = "time";
            org_hide_leading_stars = true;
            org_hide_emphasis_markers = true;
            org_startup_indented = true;
            org_agenda_span = "week";
            org_capture_templates = {
              t = {
                description = "Task";
                template = "* TODO %?\n  %u";
                target = "~/nextcloud/org/inbox.org";
              };
              n = {
                description = "Note";
                template = "* %?\n  %u";
                target = "~/nextcloud/org/notes.org";
              };
              j = {
                description = "Journal";
                template = "* %<%H:%M> %?";
                target = "~/nextcloud/org/journal.org";
                datetree = true;
              };
            };
          };
        };

        # orgmode ships its own blink-cmp source (tags, TODO keywords, #+ directives, ...)
        vim.autocomplete.blink-cmp.setupOpts.sources = {
          per_filetype.org = ["orgmode"];
          providers.orgmode = {
            name = "Orgmode";
            module = "orgmode.org.autocompletion.blink";
            fallbacks = ["buffer"];
          };
        };

        vim.luaConfigRC.orgmode-buffer = ''
          vim.api.nvim_create_autocmd("FileType", {
            pattern = "org",
            callback = function()
              vim.opt_local.conceallevel = 2
              vim.opt_local.concealcursor = "nc"
              vim.opt_local.wrap = true
              vim.opt_local.linebreak = true
            end,
          })
        '';

        # ── Ansible ───────────────────────────────────────────────────────
        vim.luaConfigRC.ansible = ''
          vim.filetype.add({
            pattern = {
              [".*/tasks/.*%.ya?ml"]     = "yaml.ansible",
              [".*/handlers/.*%.ya?ml"]  = "yaml.ansible",
              [".*/roles/.*%.ya?ml"]     = "yaml.ansible",
              [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
              [".*playbook.*%.ya?ml"]    = "yaml.ansible",
            },
          })

          vim.lsp.config('ansiblels', {
            cmd = { 'ansible-language-server', '--stdio' },
            filetypes = { 'yaml.ansible' },
            root_markers = { 'ansible.cfg', '.ansible-lint', 'galaxy.yml' },
            settings = {
              ansible = {
                ansible = { path = 'ansible' },
                executionEnvironment = { enabled = false },
                python = { interpreterPath = 'python3' },
                validation = {
                  enabled = true,
                  lint = { enabled = true, path = 'ansible-lint' },
                },
              },
            },
          })
          vim.lsp.enable('ansiblels')
        '';

        # ── Python :make ─────────────────────────────────────────────────
        vim.luaConfigRC.python-makeprg = ''
          vim.api.nvim_create_autocmd("FileType", {
            pattern = "python",
            callback = function()
              vim.opt_local.makeprg = "python3 %"
            end,
          })
        '';

        # ── ROOT macro :make ─────────────────────────────────────────────
        # .C is detected as filetype "cpp", not its own filetype, so match
        # on the filename itself rather than FileType to avoid touching
        # regular .cpp/.cxx files.
        vim.luaConfigRC.root-makeprg = ''
          vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
            pattern = "*.C",
            callback = function()
              vim.opt_local.makeprg = "root -l -b -q %"
            end,
          })
        '';

        # ── :Format command ───────────────────────────────────────────────
        vim.luaConfigRC.conform-format-command = ''
          vim.api.nvim_create_user_command("Format", function(args)
            local range = nil
            if args.count ~= -1 then
              local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
              range = {
                start = { args.line1, 0 },
                ["end"] = { args.line2, end_line:len() },
              }
            end
            require("conform").format({ async = true, lsp_format = "fallback", range = range })
          end, { range = true })
        '';
      };
    };
  };
}
