
{ pkgs, ... }: {

  # Don't load anything from ~/.config/nvim
  wrapRc = true;
  diagnostic.settings.virtual_text = true;
 
  clipboard.providers.wl-copy.enable = true;
  globals = {
    mapleader      = " ";
    maplocalleader = " ";
    have_nerd_font = true;
  };
  opts = {
    number      = true;
    mouse       = "a";
    showmode    = false;      # already shown in the statusline
    clipboard   = "unnamedplus";
    breakindent = true;
    undofile    = true;
    ignorecase  = true;       # case-insensitive search
    smartcase   = true;       # unless a capital letter is used
    signcolumn  = "yes";
    updatetime  = 250;
    timeoutlen  = 300;
    splitright  = true;
    splitbelow  = true;
    list        = true;       # show whitespace characters
    inccommand  = "split";    # live preview for :s
    cursorline  = true;
    scrolloff   = 10;
    confirm     = true;       # ask to save instead of failing

    shiftwidth  = 4;
    tabstop     = 4;
    softtabstop = 4;
    expandtab   = true;
  }; 

    # Keymaps
  keymaps = [
    # Clear search highlight
    { mode = "n"; key = "<Esc>"; action = "<cmd>nohlsearch<CR>"; }

    # Open diagnostics list
    {
      mode = "n"; key = "<leader>q";
      action.__raw = "vim.diagnostic.setloclist";
      options.desc = "Open diagnostic [Q]uickfix list";
    }

    # Easier way to exit terminal mode
    {
      mode = "t"; key = "<Esc><Esc>";
      action = "<C-\\><C-n>";
      options.desc = "Exit terminal mode";
    }

    # Navigate between splits with ctrl+hjkl
    { mode = "n"; key = "<C-h>"; action = "<C-w><C-h>"; options.desc = "Move focus left";  }
    { mode = "n"; key = "<C-l>"; action = "<C-w><C-l>"; options.desc = "Move focus right"; }
    { mode = "n"; key = "<C-j>"; action = "<C-w><C-j>"; options.desc = "Move focus down";  }
    { mode = "n"; key = "<C-k>"; action = "<C-w><C-k>"; options.desc = "Move focus up";    }

    # Arrow keys show a reminder to use hjkl (normal + visual)
    { mode = ["n" "v"]; key = "<Up>";    action = "<cmd>echo 'Use K instead'<CR>"; }
    { mode = ["n" "v"]; key = "<Down>";  action = "<cmd>echo 'Use J instead'<CR>"; }
    { mode = ["n" "v"]; key = "<Left>";  action = "<cmd>echo 'Use H instead'<CR>"; }
    { mode = ["n" "v"]; key = "<Right>"; action = "<cmd>echo 'Use L instead'<CR>"; }

    # Arrow keys in insert mode (needs <C-o> to run a command)
    { mode = "i"; key = "<Up>";    action = "<C-o><cmd>echo 'Use K instead'<CR>"; }
    { mode = "i"; key = "<Down>";  action = "<C-o><cmd>echo 'Use J instead'<CR>"; }
    { mode = "i"; key = "<Left>";  action = "<C-o><cmd>echo 'Use H instead'<CR>"; }
    { mode = "i"; key = "<Right>"; action = "<C-o><cmd>echo 'Use L instead'<CR>"; }
  ];


  autoGroups."kickstart-highlight-yank" = { clear = true; };

  autoCmd = [{
    event    = [ "TextYankPost" ];
    desc     = "Briefly highlight yanked text";
    group    = "kickstart-highlight-yank";
    callback.__raw = "function() vim.hl.on_yank() end";
  }];


  colorschemes.gruvbox = {
    enable = true;
    settings.italic.comments = false;
  };


  plugins = {

    guess-indent.enable = true;

    gitsigns = {
      enable = true;
      settings.signs = {
        add          = { text = "+"; };
        change       = { text = "~"; };
        delete       = { text = "_"; };
        topdelete    = { text = "‾"; };
        changedelete = { text = "~"; };
      };
    };

    # Shows available keybinds as you type
    which-key = {
      enable = true;
      settings = {
        delay = 0;
        icons.mappings = true;
        spec = [
          { __unkeyed-1 = "<leader>s"; group = "[S]earch"; }
          { __unkeyed-1 = "<leader>t"; group = "[T]oggle"; }
          { __unkeyed-1 = "<leader>h"; group = "Git [H]unk"; mode = ["n" "v"]; }
        ];
      };
    };

    # Fuzzy finder for files, grep, buffers
    telescope = {
      enable = true;
      extensions.fzf-native.enable = true;
      extensions.ui-select = {
        enable = true;
        settings.specific_opts.codeactions = true;
      };
      keymaps = {
        "<leader>sh"       = { action = "help_tags";   options.desc = "[S]earch [H]elp"; };
        "<leader>sk"       = { action = "keymaps";     options.desc = "[S]earch [K]eymaps"; };
        "<leader>sf"       = { action = "find_files";  options.desc = "[S]earch [F]iles"; };
        "<leader>ss"       = { action = "builtin";     options.desc = "[S]earch [S]elect Telescope"; };
        "<leader>sw"       = { action = "grep_string"; options.desc = "[S]earch current [W]ord"; };
        "<leader>sg"       = { action = "live_grep";   options.desc = "[S]earch by [G]rep"; };
        "<leader>s."       = { action = "oldfiles";    options.desc = "[S]earch Recent Files"; };
        "<leader><leader>" = { action = "buffers";     options.desc = "[ ] Find existing buffers"; };
      };
    };

    # Completion engine
    blink-cmp = {
      enable = true;
      settings = {
        keymap.preset = "default";
        appearance.nerd_font_variant = "mono";
        completion.documentation = {
          auto_show = true;
          auto_show_delay_ms = 500;
        };
        sources = {
          default = [ "lsp" "path" ];
          
        };
        snippets.preset = "default";
        fuzzy.implementation = "lua";
        signature.enabled = true;
      };
    };
    # LSP Servers
    lsp = {
      enable = true;
      servers = {
        rust_analyzer = { enable = true; installCargo = true; installRustc = true; };
        clangd.enable = true;       # C / C++
        pyright.enable = true;      # Python
        nil_ls.enable = true;       # Nix
        };
    };

    # Syntax highlighting and code understanding
    treesitter = {
      enable = true;
      nixGrammars = true;
      settings = {
        auto_install = false;   # nix handles parser installation
        highlight.enable = true;
        indent = {
          enable = true;
        };
      };
    };
    # Autopairs and devicons 
    nvim-autopairs.enable = true;
    web-devicons.enable = true;


    # Highlight TODO, NOTE, etc. in comments
    todo-comments = {
      enable = true;
    };

    # Small QoL modules
    mini = {
      enable = true;
      modules = {
        ai       = { n_lines = 500; };    # better around/inside textobjects
        surround = {};                      # add/delete/change surroundings
        statusline = { use_icons = true; }; # bottom status bar
      };
    };
};
  

  extraPackages = with pkgs; [
    rustfmt
    clang-tools   # provides clang-format
    ruff
    alejandra
  ];

 }
