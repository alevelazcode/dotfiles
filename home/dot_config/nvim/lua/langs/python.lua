-- Python: ty where the project opted in, basedpyright elsewhere (after/lsp/*), ruff always.
---@type LangSpec
return {
  parsers = { "python", "requirements" },
  servers = { "ty", "basedpyright", "ruff" },
  formatters = { python = { "ruff_organize_imports", "ruff_format" } },
  dap = function(dap)
    local function python()
      local venv = vim.env.VIRTUAL_ENV or (vim.uv.fs_stat(".venv") and vim.fn.getcwd() .. "/.venv")
      if vim.fn.has("win32") == 1 then
        return venv and venv .. "/Scripts/python.exe" or "python"
      end
      return venv and venv .. "/bin/python" or "python3"
    end
    dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
    dap.configurations.python = {
      { type = "python", request = "launch", name = "Launch file", program = "${file}", pythonPath = python },
      {
        type = "python",
        request = "launch",
        name = "FastAPI (uvicorn app.main:app)",
        module = "uvicorn",
        args = { "app.main:app", "--reload" },
        pythonPath = python,
      },
      {
        type = "python",
        request = "launch",
        name = "pytest current file",
        module = "pytest",
        args = { "${file}" },
        pythonPath = python,
      },
    }
  end,
}
