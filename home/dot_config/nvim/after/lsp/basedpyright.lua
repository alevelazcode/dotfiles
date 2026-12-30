-- Type checking for Python projects that don't use ty. Lint/imports belong to ruff,
-- so basedpyright's own import organizer and unused-code hints are switched off.
local root = require("util.root")

---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    local dir = root.python(bufnr)
    if not root.uses_ty(dir) then
      on_dir(dir)
    end
  end,
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = "standard",
        diagnosticMode = "openFilesOnly",
        inlayHints = { callArgumentNames = true, functionReturnTypes = true, variableTypes = true },
      },
    },
  },
}
