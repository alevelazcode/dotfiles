-- Installs the Mason packages declared by the language registry.
-- Runs once per session after mason loads; `:ToolsInstall` forces a pass, `:ToolsUpdate` upgrades.
local M = {}

local function each_package(fn)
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
  end)
end

function M.install_missing()
  each_package(function(pkg)
    if not pkg:is_installed() and not pkg:is_installing() then
      pkg:install()
    end
  end)
end

function M.update_all()
  each_package(function(pkg)
    if pkg:is_installed() and not pkg:is_installing() and pkg:get_installed_version() ~= pkg:get_latest_version() then
      pkg:install()
    end
  end)
end

return M
