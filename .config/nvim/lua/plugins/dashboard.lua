return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 900,
  opts = {
    dashboard = {
      enabled = true,
      width = 50,
      sections = {
        { section = "header" },
        { section = "keys", padding = 1 },
        { section = "recent_files", title = "Recent files", limit = 5, padding = 1 },
        { section = "projects", title = "Projects", limit = 3, padding = 1 },
        { section = "startup" },
      },
    },
  },
}
