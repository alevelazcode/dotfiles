-- Only on pipeline files (azure-pipelines*.yml, .azure/**, pipelines/**); the server would
-- otherwise validate every YAML buffer (serverless.yml, compose, Maestro flows) against
-- the Azure Pipelines schema.
local function is_pipeline(path)
  return vim.fs.basename(path):match("^azure%-pipelines.*%.ya?ml$") ~= nil
    or path:match("/%.azure/.*%.ya?ml$") ~= nil
    or path:match("/pipelines/.*%.ya?ml$") ~= nil
end

---@type vim.lsp.Config
return {
  root_dir = function(bufnr, on_dir)
    local path = vim.api.nvim_buf_get_name(bufnr)
    if is_pipeline(path) then
      on_dir(vim.fs.root(bufnr, ".git") or vim.fs.dirname(path))
    end
  end,
}
