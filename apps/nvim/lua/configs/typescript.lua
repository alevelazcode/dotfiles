-- Picks the TypeScript server per project:
--   TypeScript <= 6 -> ts_ls (typescript-language-server, wraps tsserver.js)
--   TypeScript >= 7 -> tsc --lsp (native Go server; TS 7 no longer ships tsserver.js)
-- Used by after/lsp/ts_ls.lua and after/lsp/tsc.lua so both never attach to the same project.
local M = {}

local cache = {} ---@type table<string, integer>

local function read_json(path)
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or #lines == 0 then
    return nil
  end
  local okj, data = pcall(vim.json.decode, table.concat(lines, "\n"))
  return okj and data or nil
end

--- Project root, same markers as nvim-lspconfig's ts_ls/tsc (lockfile, then .git)
function M.root(bufnr)
  local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
  return vim.fs.root(bufnr, { lockfiles, { ".git" } }) or vim.fn.getcwd()
end

--- Major version of the project's TypeScript (installed, else declared in package.json). 0 if unknown.
function M.major(root)
  if cache[root] then
    return cache[root]
  end
  local installed = read_json(vim.fs.joinpath(root, "node_modules/typescript/package.json"))
  local version = installed and installed.version
  if not version then
    local pkg = read_json(vim.fs.joinpath(root, "package.json")) or {}
    local deps = vim.tbl_extend("force", pkg.dependencies or {}, pkg.devDependencies or {})
    version = type(deps.typescript) == "string" and deps.typescript:match "%d+" or nil
  end
  local major = tonumber(version and version:match "^%D*(%d+)") or 0
  cache[root] = major
  return major
end

return M
