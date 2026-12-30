-- Component frameworks: Vue (hybrid mode through ts_ls), Angular, Svelte 5.
local web = require("util.format").web

---@type LangSpec
return {
  parsers = { "vue", "angular", "svelte" },
  servers = { "vue_ls", "angularls", "svelte" },
  tools = { "vue-language-server", "angular-language-server", "svelte-language-server" },
  formatters = {
    vue = web,
    svelte = web,
    htmlangular = web,
  },
  -- Neovim detects htmlangular from control flow (@if, *ngIf, ng-template); templates
  -- with only bindings ({{ }}, (click)) would stay `html` without the naming convention
  filetypes = { pattern = { [".*%.component%.html"] = "htmlangular" } },
}
