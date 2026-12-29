-- Small snacks picker for worktrunk (`wt`). Spec and keymaps: lua/plugins/wt.lua
--   <CR>   switch to the worktree (runs wt hooks, then :cd there)
--          if nothing matches, create a worktree for the typed branch name
--   <S-CR> create a worktree for the typed branch name
--   <C-x>  remove the worktree (wt decides whether the branch is deleted)
-- pick({ remotes = true }) also lists remote branches; <CR> on one creates a tracking worktree
local M = {}

---@param msg string
---@param level? integer
local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "wt" })
end

--- Decode wt's JSON with JSON null as Lua nil (e.g. `head` is null on a branch without commits).
---@param s string
local function decode(s)
  return vim.json.decode(s, { luanil = { object = true, array = true } })
end

--- Run wt asynchronously in the current directory; on_done runs on the main loop.
---@param args string[]
---@param on_done fun(stdout: string)
local function wt(args, on_done)
  vim.system(vim.list_extend({ "wt" }, args), { text = true, cwd = vim.fn.getcwd() }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        local err = (res.stderr or ""):gsub("\27%[[%d;]*m", "")
        return notify("wt " .. table.concat(args, " ") .. " failed:\n" .. vim.trim(err), vim.log.levels.ERROR)
      end
      on_done(res.stdout or "")
    end)
  end)
end

---@param args string[] arguments for `wt switch`
local function switch(args)
  wt(vim.list_extend({ "switch", "--no-cd", "--format=json" }, args), function(stdout)
    local ok, res = pcall(decode, stdout)
    if not ok or not res.path then
      return notify("Could not parse wt output:\n" .. stdout, vim.log.levels.ERROR)
    end
    vim.cmd.cd(vim.fn.fnameescape(res.path))
    notify(("%s %s → %s"):format(res.action, res.branch, vim.fn.fnamemodify(res.path, ":~")))
  end)
end

---@param branch string
local function create(branch)
  branch = vim.trim(branch or "")
  if branch == "" then
    return notify("Type a branch name to create a worktree", vim.log.levels.WARN)
  end
  switch({ "--create", branch })
end

---@param opts? { remotes?: boolean } remotes: also list remote branches; picking one creates a tracking worktree
function M.pick(opts)
  opts = opts or {}
  local cmd = { "wt", "list", "--format=json" }
  if opts.remotes then
    table.insert(cmd, "--remotes")
  end
  local res = vim.system(cmd, { text = true }):wait()
  if res.code ~= 0 then
    return notify(vim.trim((res.stderr or ""):gsub("\27%[[%d;]*m", "")), vim.log.levels.ERROR)
  end
  local items, local_branches, remote_items = {}, {}, {}
  for _, it in ipairs(decode(res.stdout).items) do
    if it.worktree and it.worktree.path then
      local_branches[it.branch] = true
      table.insert(items, {
        text = it.branch .. " " .. it.worktree.path,
        branch = it.branch,
        path = it.worktree.path,
        current = it.worktree.current,
        main = it.worktree.main,
        symbols = it.display and it.display.symbols or "",
        subject = it.head and it.head.subject or "",
      })
    elseif it.remote then
      table.insert(remote_items, {
        text = it.remote .. "/" .. it.branch,
        branch = it.branch,
        remote = it.remote,
        subject = it.head and it.head.subject or "",
      })
    end
  end
  -- remote branches after worktrees, skipping ones that already have a worktree (e.g. origin/main)
  for _, item in ipairs(remote_items) do
    if not local_branches[item.branch] then
      table.insert(items, item)
    end
  end

  Snacks.picker.pick({
    title = opts.remotes and "Worktrees + remote branches" or "Worktrees",
    items = items,
    layout = { preset = "select" },
    format = function(item)
      if item.remote then
        return {
          { "  " },
          { item.remote .. "/", "Comment" },
          { item.branch, "Normal" },
          { "  (remote, creates worktree)", "Comment" },
          { "  " .. item.subject, "NonText" },
        }
      end
      return {
        { item.current and "@ " or item.main and "^ " or "  ", "Special" },
        { item.branch, item.current and "Title" or "Normal" },
        { " " .. item.symbols, "DiagnosticWarn" },
        { "  " .. vim.fn.fnamemodify(item.path, ":~"), "Comment" },
        { "  " .. item.subject, "NonText" },
      }
    end,
    confirm = function(picker, item)
      local input = picker.input:get()
      picker:close()
      if item then
        switch({ item.branch })
      else
        create(input)
      end
    end,
    actions = {
      wt_create = function(picker)
        local input = picker.input:get()
        picker:close()
        create(input)
      end,
      wt_remove = function(picker, item)
        if not item then
          return
        end
        if item.remote then
          return notify("Remote branch has no worktree to remove", vim.log.levels.WARN)
        end
        if item.current then
          return notify("Not removing the worktree you are in; switch away first", vim.log.levels.WARN)
        end
        picker:close()
        wt({ "remove", "--foreground", item.branch }, function()
          notify("Removed worktree " .. item.branch)
        end)
      end,
    },
    win = {
      input = {
        keys = {
          ["<S-CR>"] = { "wt_create", mode = { "i", "n" } },
          ["<C-x>"] = { "wt_remove", mode = { "i", "n" } },
        },
      },
    },
  })
end

return M
