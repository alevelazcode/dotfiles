-- YAML with SchemaStore, GitLab CI and Azure Pipelines language servers.
---@type LangSpec
return {
  parsers = { "yaml" },
  servers = { "yamlls", "gitlab_ci_ls", "azure_pipelines_ls" },
  tools = { "yaml-language-server", "gitlab-ci-ls", "azure-pipelines-language-server" },
  formatters = { yaml = require("util.format").web },
  filetypes = {
    filename = { [".gitlab-ci.yml"] = "yaml.gitlab" },
    pattern = { [".*/%.gitlab/ci/.*%.ya?ml"] = "yaml.gitlab" },
  },
}
