-- Installs the Mason packages declared by the language registry.
-- Runs once per session after mason loads; `:ToolsInstall` forces a pass, `:ToolsUpdate` upgrades.
-- Headless (topgrade): nvim --headless -c "lua require('util.mason').update_all({ wait = true })" -c qa
local M = {}

local function each_package(fn, done)
  local registry = require("mason-registry")
  registry.refresh(function()
    for _, name in ipairs(require("util.langs").list("tools")) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok then
        fn(pkg)
      else
        vim.notify("Mason: unknown package " .. name, vim.log.levels.WARN)
      end
    end
    if done then
      done()
    end
  end)
end

---Blocks until no registry package is installing (headless runs).
local function wait_for_installs()
  local registry = require("mason-registry")
  vim.wait(600000, function()
    for _, name in ipairs(require("util.langs").list("tools")) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and pkg:is_installing() then
        return false
      end
    end
    return true
  end, 500)
end

---@param opts? { wait?: boolean }
local function run(selector, opts)
  local finished = false
  each_package(function(pkg)
    if not pkg:is_installing() and selector(pkg) then
      pkg:install()
    end
  end, function() finished = true end)
  if opts and opts.wait then
    vim.wait(120000, function() return finished end, 100)
    wait_for_installs()
  end
end

---@param opts? { wait?: boolean }
function M.install_missing(opts)
  run(function(pkg) return not pkg:is_installed() end, opts)
end

---@param opts? { wait?: boolean }
function M.update_all(opts)
  run(function(pkg)
    return pkg:is_installed() and pkg:get_installed_version() ~= pkg:get_latest_version()
  end, opts)
end

return M
