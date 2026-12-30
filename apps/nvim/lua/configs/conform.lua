-- Web: Biome only in projects with biome.json (require_cwd), otherwise Prettier.
local web = { "biome", "prettier", stop_after_first = true }

---@type conform.setupOpts
return {
  default_format_opts = {
    lsp_format = "fallback",
  },

  formatters = {
    biome = { require_cwd = true },
  },

  formatters_by_ft = {
    lua = { "stylua" },
    -- Python: same toolchain as the projects (ruff)
    python = { "ruff_organize_imports", "ruff_format" },
    -- PHP/Laravel: the project's vendor/bin/pint (needs php-cli)
    php = { "pint" },
    -- Go: imports + formatting + line length
    go = { "goimports-reviser", "gofmt", "golines" },
    rust = { "rustfmt" },
    yaml = { "yamlfmt" },
    json = web,
    jsonc = web,
    -- Web development
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
    vue = { "prettier" },
    svelte = { "prettier" },
    css = web,
    scss = { "prettier" },
    html = { "prettier" },
    markdown = { "prettier" },
    graphql = { "prettier" },
    -- Terraform
    terraform = { "terraform_fmt" },
    tf = { "terraform_fmt" },
    ["terraform-vars"] = { "terraform_fmt" },
    -- Shell
    sh = { "shfmt" },
    bash = { "shfmt" },
    -- SQL
    sql = { "sqlfluff" },
  },
}
