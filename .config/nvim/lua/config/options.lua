-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local opt = vim.opt

opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = -1 -- follow shiftwidth (filetypes override it)
opt.shiftwidth = 4

-- Obsidian vault, used by the obsidian/bases/dataview specs, the snacks create_file action, and autocmds
vim.g.obsidian_vault = vim.fn.expand("~/Documents/obsidian-palace")
