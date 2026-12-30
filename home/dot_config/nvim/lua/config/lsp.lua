-- Native LSP (vim.lsp.config / vim.lsp.enable). Server list comes from lua/langs/*,
-- per-server settings from after/lsp/<server>.lua, defaults from nvim-lspconfig's lsp/.

-- Inline diagnostics like Zed: text at end of line, full message on the current line
vim.diagnostic.config({
  severity_sort = true,
  update_in_insert = false,
  underline = true,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  float = { border = "rounded", source = "if_many" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "\u{f057} ",
      [vim.diagnostic.severity.WARN] = "\u{f071} ",
      [vim.diagnostic.severity.INFO] = "\u{f05a} ",
      [vim.diagnostic.severity.HINT] = "󰌵 ",
    },
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local function map(mode, lhs, rhs, desc, nowait)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc, nowait = nowait })
    end
    local pick = function(source) return function() Snacks.picker[source]() end end

    -- Navigation (Zed: g d / g shift-d / g i / g r / g t; K hover is built in).
    -- `gr` is nowait so it doesn't stall on the built-in grn/gra/grr prefix
    -- (rename/actions live on <leader>lr / <leader>la).
    map("n", "gd", pick("lsp_definitions"), "Go to definition")
    map("n", "gD", "<cmd>vsplit | lua vim.lsp.buf.definition()<cr>", "Definition in split")
    map("n", "gi", pick("lsp_implementations"), "Go to implementation")
    map("n", "gr", pick("lsp_references"), "References", true)
    map("n", "gt", pick("lsp_type_definitions"), "Go to type definition")
    map("n", "<leader>li", "<cmd>vsplit | lua vim.lsp.buf.implementation()<cr>", "Implementation in split")
    map("n", "<leader>ls", pick("lsp_workspace_symbols"), "Workspace symbols")
    map("n", "<leader>lS", pick("lsp_symbols"), "Document symbols")
    map("n", "<leader>lr", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "x" }, "<leader>la", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>lR", function() Snacks.rename.rename_file() end, "Rename file")
    map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")

    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
    if client:supports_method("textDocument/foldingRange") then
      local win = vim.fn.bufwinid(ev.buf)
      if win ~= -1 then
        vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
        vim.wo[win][0].foldtext = "v:lua.vim.lsp.foldtext()"
      end
    end
  end,
})

-- Copilot ghost text through Neovim's own inline completion (accepted with <Tab>, see plugins/completion.lua)
vim.lsp.inline_completion.enable()

vim.lsp.enable(require("util.langs").list("servers"))
