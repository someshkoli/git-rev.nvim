local M = {}

M.defaults = {
  -- Add your default configuration options here
}

function M.setup(opts)
  return vim.tbl_deep_extend("force", M.defaults, opts or {})
end

return M
