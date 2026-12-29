-- Cloak masks only on BufEnter, which leaves two gaps:
-- 1. `nvim .env`: LazyVim's snacks.quickfile redraws on BufReadPost, before BufEnter.
--    The BufReadPost autocmd below is created in `init`, before snacks sets up its own,
--    so it runs first and the first frame is already masked.
-- 2. snacks picker previews fire no BufEnter: the file previewer is wrapped to mask them.
---@param buf integer
---@param file string
local function recloak(buf, file)
  local ok, cloak = pcall(require, "cloak")
  if ok and cloak.opts.enabled and vim.api.nvim_buf_is_valid(buf) then
    -- cloak works on the current buffer
    vim.api.nvim_buf_call(buf, function()
      cloak.recloak_file(file)
    end)
  end
end

return {
  {
    "laytan/cloak.nvim",
    lazy = false,
    init = function()
      vim.api.nvim_create_autocmd("BufReadPost", {
        group = vim.api.nvim_create_augroup("cloak_early", { clear = true }),
        callback = function(ev)
          recloak(ev.buf, ev.file)
        end,
      })
    end,
    opts = {
      patterns = {
        { file_pattern = ".env*", cloak_pattern = "=.+", replace = nil },
        { file_pattern = "*credential*", cloak_pattern = "=.+", replace = nil },
        { file_pattern = "*secret*", cloak_pattern = "=.+", replace = nil },
      },
    },
    config = function(_, opts)
      require("cloak").setup(opts)
      local preview = require("snacks.picker.preview")
      local file_preview = preview.file
      preview.file = function(ctx)
        file_preview(ctx)
        local file = ctx.item.file or (ctx.item.buf and vim.api.nvim_buf_get_name(ctx.item.buf))
        if file then
          recloak(ctx.buf, file)
        end
      end
    end,
  },
}
