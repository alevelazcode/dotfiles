-- Formatter selection shared by language specs.
-- Rule: only format with the tool the project configures. A repo without a formatter
-- config is never rewritten with foreign defaults (no LSP fallback for these filetypes).
local M = {}

---Web formatter per project: Biome where biome.json exists, oxfmt where configured,
---otherwise Prettier (prettierd daemon first) where the project uses it (see prettier_root).
---@param bufnr integer
function M.web(bufnr)
  if vim.fs.root(bufnr, { "biome.json", "biome.jsonc" }) then
    return { "biome-check", lsp_format = "never" }
  end
  if vim.fs.root(bufnr, { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts" }) then
    return { "oxfmt", lsp_format = "never" }
  end
  return { "prettierd", "prettier", stop_after_first = true, lsp_format = "never" }
end

local prettier_configs = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.toml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.ts",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
  "prettier.config.ts",
}

---conform `cwd` for prettier/prettierd: the project root when it configures Prettier or
---declares it as a dependency (repos running `prettier --write .` with defaults); nil
---otherwise, which with `require_cwd` disables the formatter.
---@return string?
function M.prettier_root(_, ctx)
  local root = vim.fs.root(ctx.dirname, prettier_configs)
  if root then
    return root
  end
  local pkg_dir = vim.fs.root(ctx.dirname, "package.json")
  local pkg = pkg_dir and require("util.root").read_json(pkg_dir .. "/package.json")
  if pkg and (pkg.prettier or (pkg.devDependencies or {}).prettier or (pkg.dependencies or {}).prettier) then
    return pkg_dir
  end
end

---ESLint `--fix` for the buffer through the attached ESLint server (synchronous, so it
---runs before the write). No-op where ESLint is not attached.
---@param bufnr integer
function M.eslint_fix(bufnr)
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "eslint" })[1]
  if not client then
    return
  end
  client:request_sync("workspace/executeCommand", {
    command = "eslint.applyAllFixes",
    arguments = { { uri = vim.uri_from_bufnr(bufnr), version = vim.lsp.util.buf_versions[bufnr] } },
  }, 3000, bufnr)
end

return M
