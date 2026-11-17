vim.keymap.set("n", "J", "<C-d>", { desc = "Half-page down" })
vim.keymap.set("n", "K", "<C-u>", { desc = "Half-page up" })
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
