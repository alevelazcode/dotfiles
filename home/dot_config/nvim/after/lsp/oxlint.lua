-- Only where the project configures oxlint (.oxlintrc.*, oxlint.config.*, package.json
-- field); otherwise ESLint owns linting and oxlint's defaults would duplicate it.
---@type vim.lsp.Config
return { workspace_required = true }
