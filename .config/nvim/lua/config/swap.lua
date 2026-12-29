-- VS Code-style moving/swapping, treesitter-aware. Keymaps live in config/keymaps.lua.
--   horizontal (left/right): swap the parameter/argument under the cursor
--   vertical   (up/down):    on a function's first line -> swap the whole function
--                            anywhere else              -> move the line (fallback for
--                            filetypes without treesitter textobjects)
local M = {}

-- NOTE: `shared` is not public API of nvim-treesitter-textobjects; if it changes,
-- detection fails quietly and vertical() falls back to moving lines.
local function at_point(capture)
  local ok, shared = pcall(require, "nvim-treesitter-textobjects.shared")
  if not ok then
    return nil
  end
  local ok2, range = pcall(shared.textobject_at_point, capture, "textobjects", 0)
  return ok2 and range or nil
end

---@param dir 1|-1
---@param capture string
local function swap(dir, capture)
  require("nvim-treesitter-textobjects.swap")[dir > 0 and "swap_next" or "swap_previous"](capture)
end

--- Swap the parameter under the cursor with its neighbour; no-op elsewhere.
---@param dir 1|-1
function M.horizontal(dir)
  if at_point("@parameter.inner") then
    swap(dir, "@parameter.inner")
  end
end

--- Swap the function when on its first line, otherwise move the current line.
---@param dir 1|-1
function M.vertical(dir)
  local fn = at_point("@function.outer") -- Range6: { start_row, start_col, start_byte, ... }
  if fn and fn[1] == vim.api.nvim_win_get_cursor(0)[1] - 1 then
    return swap(dir, "@function.outer")
  end
  -- clamp to the buffer so the first/last line does not raise E16
  local cur, last = vim.fn.line("."), vim.fn.line("$")
  local target = math.max(1, math.min(cur + dir * vim.v.count1, last))
  if target == cur then
    return
  end
  -- `:move N` puts the line below line N
  vim.cmd("move " .. (dir > 0 and target or target - 1))
  vim.cmd("normal! ==")
end

return M
