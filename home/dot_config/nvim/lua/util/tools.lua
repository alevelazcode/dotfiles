-- Install directories of mise tools, for the few integrations that need files inside a
-- package rather than an executable on PATH (Vue's TypeScript plugin, js-debug's DAP
-- server). Resolved on first use only, so startup never spawns mise.
local M = {}

local cache = {} ---@type table<string, string|false>

---@param tool string  mise tool id, e.g. "npm:@vue/language-server"
---@return string?     install dir, or nil (with a warning) when the tool is missing
function M.where(tool)
  if cache[tool] == nil then
    local ok, res = pcall(function()
      return vim.system({ "mise", "where", tool }, { text = true }):wait()
    end)
    local dir = ok and res.code == 0 and vim.trim(res.stdout) or ""
    cache[tool] = dir ~= "" and dir or false
    if not cache[tool] then
      vim.notify(("%s is not installed: run `mise install`"):format(tool), vim.log.levels.WARN)
    end
  end
  return cache[tool] or nil
end

return M
