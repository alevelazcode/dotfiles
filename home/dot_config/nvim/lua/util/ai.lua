-- AI commit message (Zed's "Generate Commit Message"): asks Claude Code for a
-- Conventional Commit from the staged diff and inserts it into the commit buffer.
local M = {}

local PROMPT = table.concat({
  "Write a git commit message for the staged diff on stdin.",
  "Conventional Commits format, imperative mood, subject <= 72 chars,",
  "optional body wrapped at 72 explaining why. Output only the message.",
}, " ")

function M.commit_message()
  if vim.fn.executable("claude") ~= 1 then
    return vim.notify("claude CLI not found", vim.log.levels.ERROR)
  end
  local diff = vim.system({ "git", "diff", "--cached", "--no-color" }, { text = true }):wait()
  if diff.code ~= 0 or vim.trim(diff.stdout) == "" then
    return vim.notify("No staged changes", vim.log.levels.WARN)
  end

  local buf = vim.api.nvim_get_current_buf()
  vim.notify("Generating commit message…")
  vim.system(
    { "claude", "-p", PROMPT },
    { stdin = diff.stdout, text = true },
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        return vim.notify("claude failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
      end
      local lines = vim.split(vim.trim(res.stdout), "\n")
      if vim.bo[buf].filetype == "gitcommit" then
        vim.api.nvim_buf_set_lines(buf, 0, 0, false, lines)
      else
        vim.fn.setreg("+", table.concat(lines, "\n"))
        vim.notify("Commit message copied to clipboard")
      end
    end)
  )
end

return M
