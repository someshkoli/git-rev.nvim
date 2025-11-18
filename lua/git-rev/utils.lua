local M = {}

-- Execute a system command and return the output
function M.execute_command(cmd)
  local handle = io.popen(cmd .. " 2>&1")
  if not handle then
    return nil, "Failed to execute command"
  end

  local result = handle:read("*a")
  handle:close()

  return result
end

-- Check if the current file is in a git repository
function M.is_git_repo()
  local result = M.execute_command("git rev-parse --is-inside-work-tree")
  return result and result:match("true") ~= nil
end

-- Get the current file path relative to git root
function M.get_relative_filepath()
  local filepath = vim.fn.expand("%:p")
  if filepath == "" then
    return nil, "No file in current buffer"
  end

  local git_root = M.execute_command("git rev-parse --show-toplevel")
  if not git_root then
    return nil, "Not in a git repository"
  end

  git_root = git_root:gsub("%s+$", "")
  local relative_path = filepath:gsub("^" .. vim.pesc(git_root) .. "/", "")

  return relative_path
end

return M
