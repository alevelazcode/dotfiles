-- Cross-language: typo checking, common parsers.
---@type LangSpec
return {
  parsers = {
    "comment",
    "regex",
    "diff",
    "query",
    "vim",
    "vimdoc",
    "printf",
    "editorconfig",
    "ssh_config",
    "csv",
    "xml",
    "http",
    "powershell",
    "kotlin",
    "swift",
    "gitcommit",
    "git_config",
    "git_rebase",
    "gitattributes",
    "gitignore",
  },
  servers = { "typos_lsp" },
}
