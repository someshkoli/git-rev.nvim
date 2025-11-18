local operations = require("git-rev.operations")

local M = {}

M.config = {
  -- Default configuration options
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

-- Export operations
M.git_discard = operations.git_discard
M.discard_current_line = operations.discard_current_line
M.discard_visual_selection = operations.discard_visual_selection
M.discard_file = operations.discard_file

return M
