-- Docker Inc's language server covers Dockerfile, Compose and Bake; hadolint lints Dockerfiles.
---@type LangSpec
return {
  parsers = { "dockerfile" },
  servers = { "docker_language_server" },
  tools = { "docker-language-server", "hadolint" },
  linters = { dockerfile = { "hadolint" } },
  filetypes = {
    pattern = {
      ["compose%.ya?ml"] = "yaml.docker-compose",
      ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
      ["compose%..*%.ya?ml"] = "yaml.docker-compose",
    },
  },
}
