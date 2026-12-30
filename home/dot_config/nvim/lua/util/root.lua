-- Project detection shared by language specs that must pick one server per project.
local M = {}

-- Parsed JSON keyed by path, invalidated by mtime (a `pnpm install` or TS upgrade is
-- picked up without restarting).
local json_cache = {} ---@type table<string, { mtime: integer, data: table|false }>

---@param path string
---@return table?
function M.read_json(path)
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return nil
  end
  local hit = json_cache[path]
  if not hit or hit.mtime ~= stat.mtime.sec then
    local ok, lines = pcall(vim.fn.readfile, path)
    local okj, data = false, nil
    if ok and #lines > 0 then
      okj, data = pcall(vim.json.decode, table.concat(lines, "\n"))
    end
    hit = { mtime = stat.mtime.sec, data = okj and data or false }
    json_cache[path] = hit
  end
  return hit.data or nil
end

---Root of a JS/TS project: nearest lockfile, else .git, else cwd.
---@param bufnr integer
function M.js(bufnr)
  local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
  return vim.fs.root(bufnr, { lockfiles, { ".git" } }) or vim.fn.getcwd()
end

---Major version of the project's TypeScript (installed, else declared). 0 when unknown.
---@param root string
function M.typescript_major(root)
  local installed = M.read_json(vim.fs.joinpath(root, "node_modules/typescript/package.json"))
  local version = installed and installed.version
  if not version then
    local pkg = M.read_json(vim.fs.joinpath(root, "package.json")) or {}
    local deps = vim.tbl_extend("force", pkg.dependencies or {}, pkg.devDependencies or {})
    version = type(deps.typescript) == "string" and deps.typescript or nil
  end
  return tonumber(version and version:match("(%d+)")) or 0
end

---Whether a Python project opted into Astral's `ty`: ty.toml, a [tool.ty] table, or ty
---declared as a dependency (e.g. `"ty==1.0.0"` in [dependency-groups]).
---@param root string
function M.uses_ty(root)
  if vim.uv.fs_stat(vim.fs.joinpath(root, "ty.toml")) then
    return true
  end
  local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, "pyproject.toml"))
  return ok
    and vim.iter(lines):any(function(l)
      return l:match("^%[tool%.ty[%].]") ~= nil or l:match("^%s*[\"']ty[%s%[<>=~!;\"']") ~= nil
    end)
end

---Nearest directory (from the buffer up) containing any of `markers`.
---@param bufnr integer
---@param markers string[]
function M.has(bufnr, markers)
  return vim.fs.root(bufnr, markers) ~= nil
end

---Root of a Python project.
---@param bufnr integer
function M.python(bufnr)
  return vim.fs.root(bufnr, { { "pyproject.toml", "ty.toml", "setup.py", "requirements.txt" }, { ".git" } })
    or vim.fn.getcwd()
end

return M
