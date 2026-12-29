return {
  {
    -- maintained fork of norcalli/nvim-colorizer.lua
    "catgoose/nvim-colorizer.lua",
    cmd = { "ColorizerAttachToBuffer", "ColorizerToggle" },
    keys = {
      { "<leader>öc", "<cmd>ColorizerToggle<cr>", desc = "Toggle Colorizer" },
    },
    opts = {
      filetypes = {}, -- no automatic attaching: only highlight buffers toggled on
    },
  },
}
