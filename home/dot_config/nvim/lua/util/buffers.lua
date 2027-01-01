-- Buffer helpers behind the Zed-style tab keymaps.
local M = {}

local closed = {} ---@type string[] stack of recently closed file paths

local function listed()
  return vim.tbl_map(function(b)
    return b.bufnr
  end, vim.fn.getbufinfo({ buflisted = 1 }))
end

local function delete(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name ~= "" then
    table.insert(closed, name)
  end
  Snacks.bufdelete({ buf = buf })
end

---Jump to the n-th listed buffer (as shown in the tabline).
function M.go_to(n)
  local buf = listed()[n]
  if buf then
    vim.api.nvim_set_current_buf(buf)
  end
end

local function close_where(pred)
  local current = vim.api.nvim_get_current_buf()
  local bufs = listed()
  local idx = vim.tbl_contains(bufs, current) and vim.fn.index(bufs, current) + 1 or 0
  for i, buf in ipairs(bufs) do
    if pred(i, idx, buf) then
      delete(buf)
    end
  end
end

function M.close_left()
  close_where(function(i, idx)
    return i < idx
  end)
end
function M.close_right()
  close_where(function(i, idx)
    return i > idx
  end)
end
function M.close_others()
  close_where(function(_, _, buf)
    return buf ~= vim.api.nvim_get_current_buf()
  end)
end

function M.close()
  delete(vim.api.nvim_get_current_buf())
end

function M.reopen()
  local path = table.remove(closed)
  if path then
    vim.cmd.edit(vim.fn.fnameescape(path))
  end
end

return M
