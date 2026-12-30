-- Filetype detection and treesitter parser mappings Neovim lacks out of the box.
-- helm_ls / docker_compose_language_service need these filetypes (yamlls also attaches to yaml.*)

-- Only inside a chart; otherwise fall through to default detection
local function in_helm_chart(ft)
  return function(path)
    if vim.fs.root(path, "Chart.yaml") then
      return ft
    end
  end
end

vim.filetype.add {
  filename = {
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
  },
  pattern = {
    [".*/templates/.*%.ya?ml"] = in_helm_chart "helm",
    [".*/templates/.*%.tpl"] = in_helm_chart "helm",
    [".*/values.*%.ya?ml"] = in_helm_chart "yaml.helm-values",
  },
}

-- .env / .env.* are detected as `env` (Neovim 0.12), whose legacy syntax only splits key/value.
-- The bash parser gives editor-grade highlighting (keys, strings, numbers, `export`, ${VAR},
-- inline comments) while the filetype stays `env`, so no shell LSP/formatter attaches.
vim.treesitter.language.register("bash", "env")
