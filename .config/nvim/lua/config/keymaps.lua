-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Copy to Clipboard" })

-- delete without yanking
vim.keymap.set({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- fix visual block indent interruption
vim.keymap.set({ "i", "n", "v" }, "<C-c>", "<Cmd>noh<CR><Esc>")
-- disable ESC to train C-c
-- vim.keymap.set({ "i", "n", "v" }, "<Esc>", "<nop>")

-- split navigation with alt
for _, key in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set({ "i", "n", "v" }, "<A-" .. key .. ">", "<cmd>wincmd " .. key .. "<cr>")
end

vim.keymap.set({ "n" }, "<leader>wo", "<c-w>o", { desc = "Close all other windows" })

vim.keymap.set({ "n", "v" }, "<leader>gd", function()
  return require("gitsigns").preview_hunk()
end, { desc = "Preview Hunk" })

vim.keymap.set({ "n" }, "<leader>ts", function()
  return Snacks.terminal.toggle()
end, { desc = "Toggle Snack Terminal" })

vim.keymap.set({ "n" }, "<leader>gK", function()
  ChangeDiagnosticsLevel({ change = 1 })
end, { desc = "Increase diagnostics level" })

vim.keymap.set({ "n" }, "<leader>gk", function()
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
for _, k in ipairs({
  { { "<A-Up>", "<A-K>" }, "'<-\" . (v:count1 + 1)", "Move selection up" },
  { { "<A-Down>", "<A-J>" }, "'>+\" . v:count1", "Move selection down" },
}) do
  local rhs = ":<C-u>execute \"'<,'>move " .. k[2] .. "<CR>gv=gv"
  for _, lhs in ipairs(k[1]) do
    vim.keymap.set("x", lhs, rhs, { silent = true, desc = k[3] })
  end
end

-- FIXME: open Trouble Qlist instead of Qlist after C-q in selector
