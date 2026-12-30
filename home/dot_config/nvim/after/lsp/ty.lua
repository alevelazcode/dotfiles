-- Astral's ty only in projects that opted in (ty.toml or [tool.ty]); basedpyright covers the rest.
local root = require("util.root")

---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    local dir = root.python(bufnr)
    if root.uses_ty(dir) then
      on_dir(dir)
    end
  end,
}
