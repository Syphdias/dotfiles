-- File extensions create_file keeps as-is in the vault; any other name gets ".md"
-- (so "Meeting 2026.12" becomes "Meeting 2026.12.md")
local vault_extensions = {
  md = true,
  base = true,
  canvas = true,
  txt = true,
  csv = true,
  json = true,
  yaml = true,
  yml = true,
  lua = true,
  py = true,
  sh = true,
}

---@param path string
---@param dir string
local function in_dir(path, dir)
  return path == dir or vim.startswith(path, dir .. "/")
end

return {
  "folke/snacks.nvim",
  -- dir = "/home/syphdias/git/private/snacks.nvim",
  ---@type snacks.Config
  opts = {
    dashboard = { enabled = false },
    indent = { animate = { enabled = false } },
    scroll = { enabled = false },
    image = {},
    picker = {
      actions = {
        -- <S-CR> in the files picker: open a new file named by the input.
        -- Relative paths are resolved against the picker's cwd (the paths <Tab> completes);
        -- in the vault, a bare name goes to _inbox/ instead. "~/..." and absolute paths work too.
        -- In the vault, ".md" is added unless the name already has a known extension.
        -- Missing parent directories are created on save (LazyVim's auto_create_dir autocmd).
        ---@param picker snacks.Picker
        create_file = function(picker)
          local input = vim.trim(picker.input:get())
          if input == "" then
            return
          end
          if vim.endswith(input, "/") then
            Snacks.notify.warn("Not a file name: " .. input)
            return
          end

          local cwd = picker:cwd() or vim.uv.cwd()
          local vault = vim.g.obsidian_vault
          local path ---@type string
          if input:match("^[~/]") then
            path = vim.fs.normalize(input)
          elseif in_dir(cwd, vault) and not input:find("/", 1, true) then
            local inbox = vault .. "/_inbox"
            if vim.fn.isdirectory(inbox) == 0 then
              Snacks.notify.warn("Vault inbox is missing: " .. inbox)
              return
            end
            path = inbox .. "/" .. input
          else
            path = vim.fs.normalize(cwd .. "/" .. input)
          end

          local ext = path:match("%.(%w+)$")
          if in_dir(path, vault) and not (ext and vault_extensions[ext:lower()]) then
            path = path .. ".md"
          end

          picker:close()
          vim.schedule(function()
            vim.cmd.edit(vim.fn.fnameescape(path))
          end)
        end,

        -- Shell-like path completion on <Tab>, over the listed paths that start with the input.
        -- Each path counts only up to its next "/", so one Tab completes at most one path segment.
        -- 1. extend the input to the longest common prefix (_pr -> _projects,
        --    _projects_ -> _projects_archive/ -> _projects_archive/flat se)
        -- 2. if that adds nothing but the input is a directory, add the "/" (_projects -> _projects/,
        --    even though _projects_archive/ also matches)
        -- 3. otherwise it is ambiguous: do nothing (_p with _periodic/, _projects/)
        -- Smart case: an all-lowercase input matches paths ignoring case, and the completed
        -- text takes the path's real case (_projects/d -> _projects/DMS.md).
        ---@param picker snacks.Picker
        complete_path = function(picker)
          local input = picker.input:get()
          local key = input == input:lower() and string.lower or function(s)
            return s
          end
          local head ---@type string? the first match's real-case spelling of the input
          local rest ---@type string? common completion after the input, up to the next "/"
          local is_dir = false
          for _, item in ipairs(picker:items()) do
            local path = item.file
            if path and key(path:sub(1, #input)) == key(input) then
              local segment = path:match("^[^/]*/?", #input + 1)
              is_dir = is_dir or segment == "/"
              head = head or path:sub(1, #input)
              rest = rest or segment
              while not vim.startswith(segment, rest) do
                rest = rest:sub(1, -2)
              end
            end
          end

          if not head then
            return -- nothing listed starts with the input
          elseif rest ~= "" then
            picker.input:set(head .. rest)
          elseif is_dir and input ~= "" then
            picker.input:set(head .. "/")
          end
        end,
      },
      win = {
        input = {
          keys = {
            ["<C-Space>"] = { "select_and_next", mode = { "i", "n" } },
            ["<Tab>"] = { "complete_path", mode = { "i", "n" } },
          },
        },
      },
      sources = {
        files = {
          hidden = true,
          win = {
            input = {
              keys = {
                ["<S-CR>"] = { "create_file", mode = { "i", "n" } },
              },
            },
          },
        },
      },
    },
  },
}
