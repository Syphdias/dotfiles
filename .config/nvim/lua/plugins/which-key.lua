return {
  "folke/which-key.nvim",
  opts = function(_, opts)
    -- hide <leader>1..9 (harpoon2 file slots)
    opts.spec = opts.spec or {}
    for i = 1, 9 do
      table.insert(opts.spec, { "<leader>" .. i, hidden = true })
    end
  end,
}
