-- PHP / Laravel: intelephense + Laravel's own LSP (routes, views, config, Blade);
-- formatting by the project's Pint, Blade by blade-formatter.
---@type LangSpec
return {
  parsers = { "php", "php_only", "phpdoc", "blade" },
  servers = { "intelephense", "laravel_lsp" },
  tools = { "intelephense", "laravel_lsp", "pint", "blade-formatter" },
  formatters = { php = { "pint" }, blade = { "blade-formatter" } },
  filetypes = { pattern = { [".*%.blade%.php"] = "blade" } },
}
