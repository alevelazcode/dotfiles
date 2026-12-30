-- Only inside Angular workspaces (angular.json / nx.json); never as a single-file server
-- on React or plain TypeScript buffers.
---@type vim.lsp.Config
return { workspace_required = true }
