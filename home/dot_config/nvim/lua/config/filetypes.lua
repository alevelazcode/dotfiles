-- Filetype detection and startup hooks contributed by lua/langs/*.
local langs = require("util.langs")

vim.filetype.add(langs.map("filetypes"))
langs.each("setup")
