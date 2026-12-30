-- Language registry (open/closed): every lua/langs/<name>.lua returns a LangSpec and
-- the core modules consume the merged result. Adding a language = adding one file.
--
---@class LangSpec
---@field parsers? string[]                      treesitter parsers (nvim-treesitter `main`)
---@field servers? string[]                      vim.lsp.enable() names; settings in after/lsp/<name>.lua
---@field tools? string[]                        Mason packages (servers, formatters, linters, adapters)
---@field formatters? table<string, conform.FiletypeFormatter>  conform formatters_by_ft
---@field linters? table<string, string[]>       nvim-lint linters_by_ft
---@field lint_markers? table<string, string[]>  linter -> project files that enable it (runs only there)
---@field filetypes? vim.filetype.add.filetypes  extra filetype detection
---@field plugins? LazySpec[]                    language-specific plugins
---@field setup? fun()                           cheap startup hook (e.g. treesitter language aliases)
---@field dap? fun(dap: table)                   registers debug adapters/configurations (run when nvim-dap loads)

local M = {}

---@type LangSpec[]?
local cache

---@return LangSpec[]
function M.all()
  if cache then
    return cache
  end
  cache = {}
  local files = vim.api.nvim_get_runtime_file("lua/langs/*.lua", true)
  table.sort(files)
  for _, file in ipairs(files) do
    local name = vim.fn.fnamemodify(file, ":t:r")
    table.insert(cache, require("langs." .. name))
  end
  return cache
end

---Concatenate a list field across all languages (deduplicated, order kept).
---@param field "parsers"|"servers"|"tools"|"plugins"
function M.list(field)
  local out, seen = {}, {}
  for _, spec in ipairs(M.all()) do
    for _, item in ipairs(spec[field] or {}) do
      local key = type(item) == "table" and (item[1] or vim.inspect(item)) or item
      if not seen[key] then
        seen[key] = true
        table.insert(out, item)
      end
    end
  end
  return out
end

---Merge a map field across all languages (later files win on conflicts).
---@param field "formatters"|"linters"|"lint_markers"|"filetypes"
function M.map(field)
  local out = {}
  for _, spec in ipairs(M.all()) do
    out = vim.tbl_deep_extend("force", out, spec[field] or {})
  end
  return out
end

---Call a function field on every language that defines it.
---@param field "setup"|"dap"
function M.each(field, ...)
  for _, spec in ipairs(M.all()) do
    if spec[field] then
      spec[field](...)
    end
  end
end

return M
