return {
  -- add more treesitter parsers
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        -- shells
        "zsh",
        "bash",
        -- git
        "diff",
        "gitcommit",
        "git_config",
        "git_rebase",
        "gitignore",
        -- python
        "python",
        "jinja",
        "jinja_inline",
        -- go
        "go",
        "gosum",
        "gomod",
        "templ",
        -- devops
        "terraform",
        "hcl",
        "pulumi",
        "nix",
        "helm",
        "just",
        -- web
        "html",
        "javascript",
        "tsx",
        "typescript",
        -- text
        "markdown",
        "markdown_inline",
        "query",
        "regex",
        -- misc
        "json",
        "yaml",
        "vim",
        "lua",
        "zig",
      },

      indent = {
        disable = {
          -- Fixes: https://github.com/nvim-treesitter/nvim-treesitter/issues/1377
          "yaml",
          -- Fixes bullet point indent with gw
          "markdown",
        },
      },

      textobjects = {
        select = {
          enable = true,
          --- Automatically jump forward to textobj, similar to targets.vim
          lookahead = true,
        },
        swap = {
          enable = true,
          swap_next = {
            ["<leader>na"] = "@parameter.inner",
            ["<leader>nm"] = "@function.outer",
          },
          swap_previous = {
            ["<leader>pa"] = "@parameter.inner",
            ["<leader>pm"] = "@function.outer",
          },
        },
      },
      incremental_selection = {
        keymaps = {
          init_selection = "<M-d>",
          node_incremental = "<M-d>",
        },
      },
    },
  },
}
