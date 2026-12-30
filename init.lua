vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

vim.env.no_proxy = (vim.env.no_proxy or "") == "" and "localhost,127.0.0.1" or vim.env.no_proxy .. ",localhost,127.0.0.1"
vim.env.NO_PROXY = vim.env.no_proxy

-- For WSL clipboard
local function _is_wsl()
  local ok, uname = pcall(vim.loop.os_uname)
  if ok and uname and uname.release then
    if (
      string.lower(uname.release):match("microsoft") or
      string.lower(uname.release):match("wsl")
    ) then
      return true
    end
  end
  if vim.fn.has("wsl") == 1 then
    return true
  end
  if vim.env.WSL_DISTRO_NAME ~= nil then
    return true
  end
  return false
end

if _is_wsl() then
  vim.g.clipboard = {
    name = 'WslClipboard',
    copy = {
      ['+'] = { 'sh', '-c', 'iconv -f utf-8 -t utf-16le | clip.exe' },
      ['*'] = { 'sh', '-c', 'iconv -f utf-8 -t utf-16le | clip.exe' },
    },
    paste = {
      ['+'] = 'powershell.exe -NoLogo -NoProfile -c "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace(\'`r\', \'\'))"',
      ['*'] = 'powershell.exe -NoLogo -NoProfile -c "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace(\'`r\', \'\'))"',
    },
    cache_enabled = 0,
  }
end

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
