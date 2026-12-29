local marker = ".teamtype"

return {
  {
    "teamtype/teamtype-nvim",
    lazy = vim.fs.root(vim.uv.cwd(), marker) == nil,
    cmd = { "TeamtypeInfo", "TeamtypeJumpToCursor", "TeamtypeFollow" },
    keys = {
      { "<leader>j", "<cmd>TeamtypeJumpToCursor<cr>", desc = "Teamtype: Jump to Cursor" },
    },
    init = function()
      local group = vim.api.nvim_create_augroup("teamtype_lazy_load", { clear = true })
      vim.api.nvim_create_autocmd("BufReadPre", {
        group = group,
        callback = function(ev)
          if vim.fs.root(ev.file, marker) then
            pcall(vim.api.nvim_del_augroup_by_id, group)
            require("lazy").load({ plugins = { "teamtype-nvim" } })
          end
        end,
      })
    end,
  },
}
