return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>t", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file tree", silent = true },
  },
  opts = {
    update_focused_file = {
      enable = true,
      update_root = false,
    },
    filters = {
      dotfiles = false,
    },
    view = {
      width = 30,
    },
    modified = {
      enable = true,
      show_on_dirs = true,
      show_on_open_dirs = true,
    },
    renderer = {
      group_empty = true,
      highlight_modified = "all",
      icons = {
        show = {
          modified = true,
        },
        glyphs = {
          modified = "●",
        },
      },
    },
  },
}
