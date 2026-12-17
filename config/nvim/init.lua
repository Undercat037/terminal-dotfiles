-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
if vim.env.SUDO_USER ~= nil or vim.env.USER == "root" then
  vim.g.clipboard = {
    name = "wl-clipboard-sudo",
    copy = {
      ["+"] = { "/usr/local/bin/nvim-wl-copy", "--type", "text/plain" },
      ["*"] = { "/usr/local/bin/nvim-wl-copy", "--primary", "--type", "text/plain" },
    },
    paste = {
      ["+"] = { "/usr/local/bin/nvim-wl-paste", "--no-newline" },
      ["*"] = { "/usr/local/bin/nvim-wl-paste", "--no-newline", "--primary" },
    },
    cache_enabled = 0,
  }
end
