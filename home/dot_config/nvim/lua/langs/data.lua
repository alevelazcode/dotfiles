-- Data / schema languages: TOML (tombi), SQL (Postgres), Prisma, GraphQL.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "toml", "sql", "prisma", "graphql" },
  servers = { "tombi", "prismals", "graphql" },
  formatters = {
    toml = { "tombi" },
    sql = { "sql_formatter" },
    graphql = web,
  },
}
