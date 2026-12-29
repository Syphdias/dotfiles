-- Local plugin: snacks picker for worktrunk (`wt`), lives in ~/.config/nvim/local/wt.nvim
-- In the picker: <CR> switch (or create if nothing matches), <S-CR> create, <C-x> remove
return {
  {
    dir = vim.fn.stdpath("config") .. "/local/wt.nvim",
    name = "wt.nvim",
    keys = {
      {
        "<leader>pww",
        function()
          require("wt").pick()
        end,
        desc = "Worktrees",
      },
      {
        "<leader>pwr",
        function()
          require("wt").pick({ remotes = true })
        end,
        desc = "Worktrees + remote branches",
      },
    },
  },

  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>pw", group = "Worktrees (wt)" },
      },
    },
  },
}
