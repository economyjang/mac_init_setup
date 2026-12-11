-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 마우스 드래그 놓으면 자동 복사 (tmux shell 동작과 통일)
vim.keymap.set("x", "<LeftRelease>", '"+y', { silent = true })
