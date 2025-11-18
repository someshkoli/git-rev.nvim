local utils = require("git-rev.utils")

local M = {}

-- Helper function to check if a file exists in HEAD
local function file_exists_in_head(filepath)
  local cmd = string.format("git cat-file -e HEAD:%s 2>/dev/null", vim.fn.shellescape(filepath))
  local result = utils.execute_command(cmd)
  return result ~= nil and result:match("fatal") == nil
end

-- Helper function to get the total line count in HEAD version of file
local function get_head_line_count(filepath)
  local cmd = string.format("git show HEAD:%s 2>/dev/null | wc -l", vim.fn.shellescape(filepath))
  local result = utils.execute_command(cmd)
  if result then
    local count = tonumber(result:match("%d+"))
    return count or 0
  end
  return 0
end

-- Discard changes for the specified line range
function M.git_discard(start_line, end_line)
  -- Check if we're in a git repository
  if not utils.is_git_repo() then
    vim.notify("Not in a git repository", vim.log.levels.ERROR)
    return false
  end

  -- Get the relative file path
  local filepath, err = utils.get_relative_filepath()
  if not filepath then
    vim.notify(err or "Failed to get file path", vim.log.levels.ERROR)
    return false
  end

  -- If no range specified, use current line
  if not start_line then
    start_line = vim.fn.line(".")
    end_line = start_line
  end

  if not end_line then
    end_line = start_line
  end

  -- Confirm with user
  local line_desc = start_line == end_line
    and string.format("line %d", start_line)
    or string.format("lines %d-%d", start_line, end_line)

  local confirm = vim.fn.confirm(
    string.format("Discard changes on %s in %s?", line_desc, filepath),
    "&Yes\n&No",
    2
  )

  if confirm ~= 1 then
    vim.notify("Discard cancelled", vim.log.levels.INFO)
    return false
  end

  -- Save current buffer to ensure we're working with latest changes
  vim.cmd("silent! write")

  -- Check if file exists in HEAD
  if not file_exists_in_head(filepath) then
    -- File is completely new, so all lines are added
    -- Just delete the specified lines
    vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, {})
    vim.notify(
      string.format("Deleted added %s", line_desc),
      vim.log.levels.INFO
    )
    return true
  end

  -- Get the total line count in HEAD version
  local head_line_count = get_head_line_count(filepath)

  -- Check if the lines we're trying to discard are beyond the HEAD version
  -- This means they are newly added lines
  if start_line > head_line_count then
    -- All lines in range are newly added, delete them
    vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, {})
    vim.notify(
      string.format("Deleted added %s", line_desc),
      vim.log.levels.INFO
    )
    return true
  end

  -- Handle mixed case: some lines exist in HEAD, some are new
  local actual_end_line = math.min(end_line, head_line_count)
  local has_added_lines = end_line > head_line_count

  -- Get the original content from HEAD for lines that exist
  local git_show_cmd = string.format(
    "git show HEAD:%s 2>/dev/null | sed -n '%d,%dp'",
    vim.fn.shellescape(filepath),
    start_line,
    actual_end_line
  )

  local original_lines_str = utils.execute_command(git_show_cmd)

  -- Split into lines
  local lines = {}
  if original_lines_str and original_lines_str ~= "" then
    for line in original_lines_str:gmatch("[^\n]*") do
      if line ~= "" or #lines > 0 then
        table.insert(lines, line)
      end
    end

    -- Remove the last empty line if present
    if #lines > 0 and lines[#lines] == "" then
      table.remove(lines)
    end
  end

  -- Replace the lines in the buffer
  -- This will replace modified lines with original content
  -- and delete any added lines beyond HEAD
  vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, lines)

  local msg = string.format("Discarded changes on %s", line_desc)
  if has_added_lines then
    msg = msg .. " (including added lines)"
  end

  vim.notify(msg, vim.log.levels.INFO)

  return true
end

-- Discard changes for the current line
function M.discard_current_line()
  return M.git_discard(vim.fn.line("."), vim.fn.line("."))
end

-- Discard changes for visual selection
function M.discard_visual_selection()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  return M.git_discard(start_line, end_line)
end

-- Discard all changes in the current file
function M.discard_file()
  local filepath, err = utils.get_relative_filepath()
  if not filepath then
    vim.notify(err or "Failed to get file path", vim.log.levels.ERROR)
    return false
  end

  local confirm = vim.fn.confirm(
    string.format("Discard all changes in %s?", filepath),
    "&Yes\n&No",
    2
  )

  if confirm ~= 1 then
    vim.notify("Discard cancelled", vim.log.levels.INFO)
    return false
  end

  local cmd = string.format("git checkout HEAD -- %s", vim.fn.shellescape(filepath))
  local result = utils.execute_command(cmd)

  if result then
    vim.cmd("edit!")  -- Reload the buffer
    vim.notify("Discarded all changes in file", vim.log.levels.INFO)
    return true
  else
    vim.notify("Failed to discard changes", vim.log.levels.ERROR)
    return false
  end
end

return M
