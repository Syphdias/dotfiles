-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Copy to Clipboard" })

-- delete without yanking
vim.keymap.set({ "n", "v" }, "<leader>D", '"_d', { desc = "Delete without yanking" })

-- fix visual block indent interruption
vim.keymap.set({ "i", "n", "v" }, "<C-c>", "<Cmd>noh<CR><Esc>", { desc = "Escape and clear hlsearch" })
-- disable ESC to train C-c
-- vim.keymap.set({ "i", "n", "v" }, "<Esc>", "<nop>")

-- split navigation with alt
for _, key in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set({ "i", "n", "v" }, "<A-" .. key .. ">", "<cmd>wincmd " .. key .. "<cr>", { desc = "Go to window " .. key })
end

vim.keymap.set({ "n" }, "<leader>wo", "<c-w>o", { desc = "Close all other windows" })

vim.keymap.set({ "n", "v" }, "<leader>gd", function()
  return require("gitsigns").preview_hunk()
end, { desc = "Preview Hunk" })

vim.keymap.set({ "n" }, "<leader>tt", function()
  return Snacks.terminal.toggle()
end, { desc = "Toggle Snack Terminal" })

-- diagnostics "verbosity" levels (config/diagnostics.lua); <leader>ud stays LazyVim's on/off toggle
vim.keymap.set({ "n" }, "<leader>uV", function()
  ChangeDiagnosticsLevel({ change = 1 })
end, { desc = "Increase diagnostics level" })

vim.keymap.set({ "n" }, "<leader>uv", function()
  local count = vim.v.count
  if count > 0 then
    ChangeDiagnosticsLevel(count)
  else
    ChangeDiagnosticsLevel({ change = -1 })
  end
end, { desc = "Set diagnostics level (with count) or decrease" })

vim.keymap.set("n", "<M-d>", "van", { remap = true, desc = "Start treesitter selection" })
vim.keymap.set("x", "<M-d>", "an", { remap = true, desc = "Expand treesitter selection" })

-- VS Code-style move/swap (logic in config/swap.lua): Alt+arrows or Alt+Shift+hjkl
for _, k in ipairs({
  { { "<A-Left>", "<A-H>" }, "horizontal(-1)", "Swap with previous parameter" },
  { { "<A-Down>", "<A-J>" }, "vertical(1)", "Move line / swap function down" },
  { { "<A-Up>", "<A-K>" }, "vertical(-1)", "Move line / swap function up" },
  { { "<A-Right>", "<A-L>" }, "horizontal(1)", "Swap with next parameter" },
}) do
  local rhs = "<Cmd>lua require('config.swap')." .. k[2] .. "<CR>"
  for _, lhs in ipairs(k[1]) do
    vim.keymap.set("n", lhs, rhs, { desc = k[3] })
    -- <C-o>: the swap runs as a normal-mode command (it queues `g@l` for dot-repeat)
    vim.keymap.set("i", lhs, "<C-o>" .. rhs, { desc = k[3] })
  end
end

vim.keymap.set("n", "<leader>ot", function()
  Snacks.picker.files({
    dirs = { vim.g.obsidian_vault .. "/_meta/templates" },

    confirm = function(picker, item)
      picker:close()

      -- `files` items usually have `file` (full path); fall back to `path` if needed
      local path = item.file or item.path
      if not path then
        vim.notify("No file path on item", vim.log.levels.ERROR)
        return
      end

      -- Read file into a Lua table of lines
      local lines = vim.fn.readfile(path)

      -- Insert lines at current cursor position in the current buffer
      local row = vim.api.nvim_win_get_cursor(0)[1] - 1
      vim.api.nvim_buf_set_lines(0, row, row, true, lines)
    end,
  })
  -- FIXME: https://www.perplexity.ai/search/08786492-0f51-4bf9-a95b-636f58ddfb7f
  -- merge frontmatter with front-matter.nvim?
end, { desc = "Obisidian Template" })

-- FIXME: open Trouble Qlist instead of Qlist after C-q in selector

-- restore Neovim defaults for <C-h>/<C-l> (LazyVim maps them to window navigation)
vim.keymap.del("n", "<C-h>")
vim.keymap.set(
  "n",
  "<C-l>",
  "<Cmd>nohlsearch<Bar>diffupdate"
    .. '<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)'
    .. "<Bar>normal! <C-L><CR>",
  { desc = ":help CTRL-L-default" }
)
